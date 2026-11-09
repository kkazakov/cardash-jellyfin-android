#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "==> flutter analyze"
flutter analyze

echo "==> dart format check"
dart format --output=none --set-exit-if-changed lib test

echo "==> flutter test"
flutter test

echo "==> all checks passed"
