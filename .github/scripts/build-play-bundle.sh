#!/usr/bin/env bash
set -euo pipefail

# Play already used code 5. Both manual and tag publishes share one workflow
# counter. The PR check exercises this script with its own disposable bundle.
version_code=$((5 + GITHUB_RUN_NUMBER))
echo "Building Android version code $version_code"

# Keep the pub step so Flutter regenerates the release plugin registrant.
flutter build appbundle --release --build-number="$version_code"
git diff --exit-code -- pubspec.lock
echo "Built Android bundle with version code **$version_code**." >> "$GITHUB_STEP_SUMMARY"
