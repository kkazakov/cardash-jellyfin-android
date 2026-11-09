#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

NAME="${1:-home}"
SDK="${ANDROID_HOME:-/opt/android-sdk}"
ADB="$SDK/platform-tools/adb"
mkdir -p docs/screenshots
"$ADB" exec-out screencap -p > "docs/screenshots/$NAME.png"
echo "Saved docs/screenshots/$NAME.png"
