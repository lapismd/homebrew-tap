#!/bin/sh
set -eu
bundle=$1
expected_identifier=$2
application_name=$3
[ -d "$bundle" ] && [ ! -L "$bundle" ] || { echo "$application_name application bundle is missing or is a symlink" >&2; exit 1; }
identifier=$(/usr/bin/plutil -extract CFBundleIdentifier raw -o - "$bundle/Contents/Info.plist")
[ "$identifier" = "$expected_identifier" ] || { echo 'Refusing to prepare a different macOS application' >&2; exit 1; }
/usr/bin/codesign --verify --deep --strict "$bundle"
attributes=$(/usr/bin/xattr -r "$bundle")
case "$attributes" in
  *com.apple.quarantine*) /usr/bin/xattr -dr com.apple.quarantine "$bundle" ;;
esac
attributes=$(/usr/bin/xattr -r "$bundle")
case "$attributes" in
  *com.apple.quarantine*) echo "Unable to remove quarantine from $application_name" >&2; exit 1 ;;
esac
/usr/bin/codesign --verify --deep --strict "$bundle"
