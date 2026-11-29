import { readFile } from "node:fs/promises";

const start = "<!-- available-releases:start -->";
const end = "<!-- available-releases:end -->";

export function renderReleaseSection({ cli, preview }) {
  if (!cli?.version || !preview?.version || !preview?.tag)
    throw Error("Both active release manifests are required");
  return [
    start,
    "## Available releases",
    "",
    "| Product | Install | Version | Upstream release |",
    "| --- | --- | --- | --- |",
    `| Lapis CLI | \`brew install lapismd/tap/lapis\` | \`${cli.version}\` | [v${cli.version}](https://github.com/lapismd/lapis-server/releases/tag/v${cli.version}) |`,
    `| Lapis Notes Preview | \`brew install --cask lapismd/tap/lapis-notes@preview\` | \`${preview.version}\` | [${preview.tag}](https://github.com/lapismd/lapis-desktop/releases/tag/${preview.tag}) |`,
    end,
  ].join("\n");
}

export function updateReleaseSection(readme, manifests) {
  const pattern = new RegExp(`${start}[\\s\\S]*?${end}`, "g");
  if ([...readme.matchAll(pattern)].length !== 1)
    throw Error("README must contain one generated available-releases section");
  return readme.replace(pattern, renderReleaseSection(manifests));
}

export async function readReleaseState(overrides = {}) {
  const read = async (path) => JSON.parse(await readFile(path, "utf8"));
  return {
    cli: overrides.cli ?? (await read("cli-manifest.json")),
    preview:
      overrides.preview ?? (await read("desktop-preview-manifest.json")),
  };
}
