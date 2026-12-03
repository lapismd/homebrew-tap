# LapisMD Homebrew tap

This public tap provides the current Lapis CLI and Lapis Notes Preview releases.
Desktop supports Apple Silicon macOS 15+ and Ubuntu 24.04 Linux ARM64/x64. The
CLI supports Apple Silicon macOS and Linux ARM64/x64. Intel macOS is not
advertised.

<!-- available-releases:start -->
## Available releases

| Product | Install | Version | Upstream release |
| --- | --- | --- | --- |
| Lapis CLI | `brew install lapismd/tap/lapis` | `2.12.1` | [v2.12.1](https://github.com/lapismd/lapis-server/releases/tag/v2.12.1) |
| Lapis Notes Preview | `brew install --cask lapismd/tap/lapis-notes@preview` | `202611.29.0-rc.2` | [desktop-v202611.29.0-rc.2](https://github.com/lapismd/lapis-desktop/releases/tag/desktop-v202611.29.0-rc.2) |
<!-- available-releases:end -->

The table is generated from the verified manifests committed beside the formula
and cask. CLI and Desktop update PRs must update it, and CI rejects stale release
metadata.

## Lapis Notes Preview

Install with current Homebrew 7:

```sh
brew tap lapismd/tap
brew trust --cask lapismd/tap/lapis-notes@preview
brew install --cask lapismd/tap/lapis-notes@preview
brew upgrade --cask lapismd/tap/lapis-notes@preview
brew uninstall --cask lapismd/tap/lapis-notes@preview
```

On macOS, open **Lapis Notes Preview** from Applications. Builds are ad-hoc
signed and unnotarized; installation verifies and prepares only that bundle.
Preview keeps its separate application profile and does not register stable
Notes URL handlers. Upgrades and uninstall preserve profiles and vaults.

On Ubuntu 24.04, install the required system libraries first:

```sh
sudo apt-get install libwebkit2gtk-4.1-0 libgtk-3-0t64 libayatana-appindicator3-1
brew install --cask lapismd/tap/lapis-notes@preview
lapis-notes-preview
```

Linux keeps the complete Tauri package in Caskroom and links its distinct
launcher and desktop entry. `HOMEBREW_XDG_DATA_HOME` takes precedence over
`XDG_DATA_HOME`, with `~/.local/share` as the default. Native receipts qualify
installation, integrity, architecture, a visible X11 window, graceful quit and
profile/vault retention; they do not claim full Linux feature parity.

The old Deno Desktop cask is retired from this tap. Its immutable historical
release archives remain available in `lapismd/lapis-notes`; this tap does not
promote them as an installable current Desktop.

## Lapis CLI

Install the independent CLI without Desktop:

```sh
brew install lapismd/tap/lapis
lapis --version
```

The formula is generated from Server's verified stable CLI manifest. Release
admission resolves the source tag, checks all three archives and hashes, and
requires native install, help/version, `brew test`, reinstall and uninstall on
the supported platform matrix.

## Release automation and recovery

Desktop publishes a qualified prerelease, then the restricted Homebrew GitHub
App opens a cask/manifest/README update PR and enables guarded auto-merge. CLI
reconciliation uses the same restricted path without creating or replacing a
Server release. All updates require **Tap checks** and **Native installation**
on macOS ARM64 and Linux ARM64/x64.

Recover an already published Desktop release without rebuilding it:

```sh
node scripts/update-cask.mjs --channel preview --release desktop-v<VERSION>
npm test
LAPIS_TAP_BREW_CHECK=1 npm run check
node scripts/open-update-pr.mjs --channel preview
```

For CLI recovery, use `--channel cli --release v<VERSION>`. Set `GH_TOKEN` to
the restricted Homebrew App installation token only for PR creation. The
scripts verify public source identity and bytes, reject downgrades or changed
same-version contents, and safely reuse an identical branch or PR.
