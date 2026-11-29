import assert from "node:assert/strict";
import { test } from "node:test";
import { openUpdatePR } from "../scripts/open-update-pr.mjs";
import { renderFormula } from "../scripts/cli.mjs";
import { renderCask } from "../scripts/cask.mjs";
import {
  renderReleaseSection,
  updateReleaseSection,
} from "../scripts/releases.mjs";
import { cliFixture } from "./cli-fixture.mjs";
import { previewFixture } from "./preview-fixture.mjs";

const preview = previewFixture("202611.29.0-rc.1");
const previousPreview = previewFixture("2026.31.6-rc.5");
const cli = cliFixture("2.10.0");
const previousCli = cliFixture();

function server({
  current,
  channel = "preview",
  failOnce = false,
  unrelated = false,
  wrongContents = false,
  behind = false,
} = {}) {
  const next = channel === "cli" ? cli : preview;
  const currentPreview =
    channel === "preview" ? (current ?? previousPreview) : previousPreview;
  const currentCli = channel === "cli" ? (current ?? previousCli) : previousCli;
  const baseState = { cli: currentCli, preview: currentPreview };
  const nextState = { ...baseState, [channel]: next };
  const baseReadme = `# Fixture tap\n\n${renderReleaseSection(baseState)}\n`;
  const files =
    channel === "cli"
      ? {
          "Formula/lapis.rb": renderFormula(next),
          "cli-manifest.json": JSON.stringify(next, null, 2) + "\n",
          "README.md": updateReleaseSection(baseReadme, nextState),
        }
      : {
          "Casks/lapis-notes@preview.rb": renderCask(next),
          "desktop-preview-manifest.json":
            JSON.stringify(next, null, 2) + "\n",
          "README.md": updateReleaseSection(baseReadme, nextState),
        };
  const baseFiles = {
    "Casks/lapis-notes@preview.rb": renderCask(currentPreview),
    "desktop-preview-manifest.json":
      JSON.stringify(currentPreview, null, 2) + "\n",
    "Formula/lapis.rb": renderFormula(currentCli),
    "cli-manifest.json": JSON.stringify(currentCli, null, 2) + "\n",
    "README.md": baseReadme,
  };
  const state = { branch: false, pull: null, calls: [], files };
  state.request = async (endpoint, options = {}) => {
    const method = options.method ?? "GET";
    state.calls.push([method, endpoint]);
    if (endpoint === "/git/ref/heads/main") return { object: { sha: "base" } };
    if (endpoint.startsWith("/contents/")) {
      const [file, ref] = endpoint.slice("/contents/".length).split("?ref=");
      const text = ref === "base" ? baseFiles[file] : files[file];
      return text
        ? {
            type: "file",
            encoding: "base64",
            content: Buffer.from(
              wrongContents && ref !== "base" ? "wrong" : text,
            ).toString("base64"),
          }
        : null;
    }
    if (endpoint.startsWith("/git/ref/heads/homebrew"))
      return state.branch ? { object: { sha: "head" } } : null;
    if (endpoint === "/git/commits/base") return { tree: { sha: "tree" } };
    if (endpoint === "/git/trees") return { sha: "tree2" };
    if (endpoint === "/git/commits") return { sha: "head" };
    if (endpoint === "/git/refs") {
      state.branch = true;
      return { object: { sha: "head" } };
    }
    if (endpoint.startsWith("/compare/"))
      return {
        files: [
          ...Object.keys(files),
          ...(unrelated ? ["spec.md"] : []),
        ].map((filename) => ({ filename, status: "modified" })),
        behind_by: behind ? 1 : 0,
      };
    if (endpoint.startsWith("/pulls?")) return state.pull ? [state.pull] : [];
    if (endpoint === "/pulls") {
      if (failOnce) {
        failOnce = false;
        throw Error("Interrupted PR creation");
      }
      state.pull = {
        number: 7,
        node_id: "pull7",
        html_url: "https://github.com/lapismd/homebrew-tap/pull/7",
        base: { ref: "main" },
      };
      return state.pull;
    }
    if (endpoint === "/graphql" || endpoint.endsWith("/update-branch"))
      return {};
    throw Error(`Unexpected API request: ${endpoint}`);
  };
  return state;
}

test("preview update PR includes the generated releases table and is retry-safe", async () => {
  const s = server();
  assert.equal(
    (await openUpdatePR(preview, { channel: "preview", request: s.request }))
      .status,
    "created",
  );
  assert.equal(
    (await openUpdatePR(preview, { channel: "preview", request: s.request }))
      .status,
    "reused",
  );
  assert.deepEqual(Object.keys(s.files).sort(), [
    "Casks/lapis-notes@preview.rb",
    "README.md",
    "desktop-preview-manifest.json",
  ]);
  assert.equal(
    s.calls.filter(
      ([method, path]) => method === "POST" && path === "/git/refs",
    ).length,
    1,
  );
  assert.equal(s.calls.filter(([, path]) => path === "/graphql").length, 2);
});

test("retry recovers a branch left before interrupted PR creation", async () => {
  const s = server({ failOnce: true });
  await assert.rejects(
    openUpdatePR(preview, { channel: "preview", request: s.request }),
    /Interrupted/,
  );
  assert.equal(
    (await openUpdatePR(preview, { channel: "preview", request: s.request }))
      .status,
    "created",
  );
  assert.equal(s.calls.filter(([, path]) => path === "/git/refs").length, 1);
});

test("merged, stale, changed and unrelated preview updates are handled safely", async () => {
  const updated = server({ current: preview });
  assert.equal(
    (
      await openUpdatePR(preview, {
        channel: "preview",
        request: updated.request,
      })
    ).status,
    "already-updated",
  );
  for (const options of [
    { current: previewFixture("202611.30.0-rc.1") },
    { unrelated: true },
    { wrongContents: true },
  ])
    await assert.rejects(
      openUpdatePR(preview, {
        channel: "preview",
        request: server(options).request,
      }),
    );
});

test("behind update branches request a checked head update", async () => {
  const s = server({ behind: true });
  await openUpdatePR(preview, { channel: "preview", request: s.request });
  assert.ok(
    s.calls.some(
      ([method, path]) => method === "PUT" && path === "/pulls/7/update-branch",
    ),
  );
});

test("CLI updates include only formula, manifest and generated releases table", async () => {
  const s = server({ channel: "cli" });
  assert.equal(
    (await openUpdatePR(cli, { channel: "cli", request: s.request })).status,
    "created",
  );
  assert.equal(
    (await openUpdatePR(cli, { channel: "cli", request: s.request })).status,
    "reused",
  );
  assert.deepEqual(Object.keys(s.files).sort(), [
    "Formula/lapis.rb",
    "README.md",
    "cli-manifest.json",
  ]);
  await assert.rejects(
    openUpdatePR(cli, {
      channel: "cli",
      request: server({ channel: "cli", unrelated: true }).request,
    }),
    /unrelated/,
  );
});
