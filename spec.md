# Homebrew distribution contract

The public `lapismd/homebrew-tap` repository serves the `lapismd/tap` Homebrew
tap. It exposes the standalone `lapis` CLI formula and the Tauri
`lapis-notes@preview` cask. The old Deno Desktop is not an active tap product;
its upstream archives remain immutable historical releases.

## Tauri Preview Desktop

1. Schema v2 is `runtime: tauri`, `channel: preview`, owned by
   `lapismd/lapis-desktop`. It requires a macOS ARM64 ZIP containing
   `Lapis Notes Preview.app` and either no Linux archives or the complete Linux
   ARM64/x64 tar.gz pair. Partial pairs, duplicate targets and unverified bytes
   fail closed.
2. Published calendar versions use `YYYYMM.D.0-rc.N`, with a real UTC calendar
   date, a positive RC number and matching `desktop-v<version>` tag. The legacy
   `2026.31.6-rc.N` line remains valid only as already-published predecessor
   state. Progression is numeric; changed source, hashes or artifacts for an
   existing version are rejected.
3. Every manifest binds one exact source commit to canonical GitHub Release
   URLs, filenames, sizes and SHA-256 checksums. The updater resolves the tag,
   verifies release/channel state and downloads every archive before accepting
   it. Authenticated API requests are limited to canonical release/tag reads,
   refuse redirects and never attach credentials to manifest/archive downloads.
4. macOS requires Apple Silicon macOS 15+, the separate
   `com.lapismd.lapis-desktop.preview` identity and profile, and no stable URL
   schemes. The ad-hoc-signed, unnotarized bundle preparation verifies that
   exact identity, removes quarantine only from the installed bundle and
   re-verifies its signature.
5. Linux retains the complete Tauri bundle in Caskroom and links only the
   source-owned `lapis-notes-preview` launcher. It installs the Preview desktop
   entry and icon under Homebrew/XDG precedence without registering stable URL
   schemes. Ubuntu 24.04 with WebKitGTK 4.1, GTK 3 and Ayatana AppIndicator is
   the qualified baseline on ARM64 and x64.
6. Installation, upgrade, reinstall and uninstall manage only application
   artifacts. Profiles, vaults and user data are preserved. Desktop bundles its
   release-built AI helpers and CLI; no separate Deno controller is required.
7. Candidate installation accepts an explicit canonical local archive only for
   CI. Production output always uses immutable public release URLs and actual
   hashes. A cask is not advertised until the complete upstream release exists.
8. Each platform job installs, reinstalls and uninstalls Preview in an
   application directory containing spaces, verifies isolated profile/vault
   retention and exercises the ordinary installed bundle. Linux additionally
   verifies resource integrity, architecture, a visible X11 window and graceful
   quit without Node or Deno on the app path. Upgrade runs when a prior different
   Preview is available.
9. A push to main repeats public acceptance against the actual official
   `lapismd/tap/lapis-notes@preview` cask. Public checks reject candidate,
   archive and previous-version overrides and require cask bytes to match the
   verified manifest.

## Standalone CLI

10. The `lapis` formula consumes only Server's published stable
    `cli-manifest.json`. It requires macOS ARM64 and Linux ARM64/x64 archives,
    one immutable source, canonical GitHub URLs, sizes and SHA-256 checksums.
11. Verification resolves the release tag to the recorded source, hashes every
    archive and confirms the source Cargo version before rendering
    `Formula/lapis.rb`. Versions are monotonic and changed same-version contents
    fail closed.
12. Each native job installs, executes help/version and `brew test`, reinstalls
    and uninstalls the real formula under a temporary tap. No Desktop install or
    credentials are required. Intel macOS is not advertised.

## Release metadata and update PRs

13. `README.md` contains one generated available-releases table sourced from
    `cli-manifest.json` and `desktop-preview-manifest.json`. It lists exactly the
    current CLI and Desktop install commands, versions and upstream release
    links. Repository checks reject stale or missing generated content.
14. A verified release opens or recovers a restricted App-authored PR containing
    exactly its formula/cask, manifest and the regenerated README. Branches with
    unrelated or differing content are rejected. Preview and CLI updates enable
    squash auto-merge behind all four required checks.
15. PR CI compares each active manifest with the explicit base checkout and
    refuses removal, downgrade or changed same-version identity. The production
    file inventory contains only the Preview cask and CLI formula; reintroducing
    an untracked cask or formula fails checks.
16. Release guidance uses Homebrew 7's cask-scoped trust command. Trust is
    limited to `lapismd/tap/lapis-notes@preview`; installation never disables
    Homebrew's trust protections for the whole tap.

17. The update-PR command MUST authenticate upstream release/tag/source reads
    with `UPSTREAM_READ_TOKEN` (or `GITHUB_TOKEN`), independently of the tap-only
    `GH_TOKEN` writer. It MUST NOT use the tap writer for upstream requests or
    send either credential to public release asset downloads. Upstream 403
    errors remain fatal; credentials do not waive identity or checksum checks.
