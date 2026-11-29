import assert from "node:assert/strict";
import { test } from "node:test";
import {
  renderReleaseSection,
  updateReleaseSection,
} from "../scripts/releases.mjs";
import { cliFixture } from "./cli-fixture.mjs";
import { previewFixture } from "./preview-fixture.mjs";

const state = {
  cli: cliFixture("2.11.0"),
  preview: previewFixture("202611.29.0-rc.1"),
};

test("available releases list both current installable products", () => {
  const section = renderReleaseSection(state);
  assert.match(section, /brew install lapismd\/tap\/lapis/);
  assert.match(section, /brew install --cask lapismd\/tap\/lapis-notes@preview/);
  assert.match(section, /2\.11\.0/);
  assert.match(section, /202611\.29\.0-rc\.1/);
  assert.doesNotMatch(section, /2026\.31\.5|lapismd\/lapis-notes\/releases/);
});

test("release refresh changes only the single generated README section", () => {
  const readme = `before\n${renderReleaseSection({
    cli: cliFixture(),
    preview: previewFixture(),
  })}\nafter\n`;
  const updated = updateReleaseSection(readme, state);
  assert.match(updated, /^before\n/);
  assert.match(updated, /\nafter\n$/);
  assert.match(updated, /2\.11\.0/);
  assert.throws(() => updateReleaseSection("no markers", state));
  assert.throws(() =>
    updateReleaseSection(`${readme}\n${renderReleaseSection(state)}`, state),
  );
});
