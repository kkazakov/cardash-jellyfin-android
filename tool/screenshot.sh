#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

NAME="${1:-home}"
if [[ -z "${ANDROID_HOME:-}" ]]; then
  for candidate in "$HOME/.local/cardash-toolchain/android-sdk" /tmp/cardash-tools/android-sdk /opt/android-sdk; do
    if [[ -d "$candidate" ]]; then ANDROID_HOME="$candidate"; break; fi
  done
fi
SDK="${ANDROID_HOME:-/opt/android-sdk}"
ADB="$SDK/platform-tools/adb"
mkdir -p docs/screenshots
"$ADB" exec-out screencap -p > "docs/screenshots/$NAME.png"
echo "Saved docs/screenshots/$NAME.png"
