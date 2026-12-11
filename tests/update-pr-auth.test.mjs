import assert from "node:assert/strict";
import { createHash } from "node:crypto";
import { mkdtemp, rm, writeFile, mkdir } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import { main } from "../scripts/open-update-pr.mjs";
import { renderChannel } from "../scripts/channels.mjs";
import { cliFixture } from "./cli-fixture.mjs";

test("update command keeps upstream read credentials separate from the tap writer", async () => {
  const root = await mkdtemp(join(tmpdir(), "tap-update-auth-"));
  const previous = process.cwd();
  const manifest = cliFixture();
  const bytes = Buffer.from("authenticated CLI fixture");
  for (const archive of manifest.archives) {
    archive.size = bytes.length;
    archive.sha256 = createHash("sha256").update(bytes).digest("hex");
  }
  await mkdir(join(root, "Formula"));
  await writeFile(join(root, "cli-manifest.json"), JSON.stringify(manifest));
  await writeFile(
    join(root, "Formula/lapis.rb"),
    renderChannel(manifest, "cli"),
  );
  const release = {
    tag_name: `v${manifest.version}`,
    draft: false,
    prerelease: false,
    assets: [
      { name: "cli-manifest.json" },
      ...manifest.archives.map((a) => ({
        name: a.file,
        size: a.size,
        browser_download_url: a.url,
      })),
    ],
  };
  try {
    process.chdir(root);
    for (const env of [
      {
        GH_TOKEN: "tap-writer",
        UPSTREAM_READ_TOKEN: "source-reader",
        GITHUB_TOKEN: "other-reader",
      },
      { GH_TOKEN: "tap-writer", GITHUB_TOKEN: "source-reader" },
      { GH_TOKEN: "tap-writer" },
    ]) {
      let reads = 0,
        downloads = 0,
        writerReached = false;
      const fetcher = async (url, options) => {
        const auth = new Headers(options?.headers).get("authorization");
        if (
          url.startsWith("https://api.github.com/repos/lapismd/lapis-server/")
        ) {
          assert.notEqual(auth, "Bearer tap-writer");
          if (auth !== "Bearer source-reader")
            return new Response("Forbidden", { status: 403 });
          assert.equal(options.redirect, "error");
          reads++;
          if (url.includes("/releases/")) return Response.json(release);
          if (url.includes("/git/ref/"))
            return Response.json({
              object: { type: "commit", sha: manifest.sourceCommit },
            });
          assert.ok(
            url.includes(
              `/contents/crates/lapis-cli/Cargo.toml?ref=${manifest.sourceCommit}`,
            ),
          );
          return Response.json({
            type: "file",
            encoding: "base64",
            content: Buffer.from(
              `[package]\nname = "lapis-cli"\nversion = "${manifest.version}"\n`,
            ).toString("base64"),
          });
        }
        assert.equal(
          options,
          undefined,
          "public assets receive no credentials",
        );
        downloads++;
        return url.endsWith("cli-manifest.json")
          ? Response.json(manifest)
          : new Response(bytes);
      };
      const request = async (endpoint) => {
        assert.equal(endpoint, "/git/ref/heads/main");
        writerReached = true;
        throw Error("verified tap writer boundary reached");
      };
      const authenticated = Boolean(
        env.UPSTREAM_READ_TOKEN || env.GITHUB_TOKEN,
      );
      await assert.rejects(
        main({ argv: ["--channel", "cli"], env, fetcher, request }),
        authenticated
          ? /verified tap writer boundary reached/
          : /CLI release request failed: 403/,
      );
      assert.equal(writerReached, authenticated);
      assert.equal(reads, authenticated ? 3 : 0);
      assert.equal(downloads, authenticated ? manifest.archives.length + 1 : 0);
    }
  } finally {
    process.chdir(previous);
    await rm(root, { recursive: true, force: true });
  }
});
