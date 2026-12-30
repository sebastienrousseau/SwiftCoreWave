#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Fails when the public API breaks code written for the last release.
# Usage: Scripts/check-api.sh [tag]   (needs the full history and tags)
set -euo pipefail
cd "$(dirname "$0")/.."

# On a release commit the newest tag is this version, so look before it.
base="${1:-$(git describe --tags --abbrev=0 --match 'v0.0.*' --exclude "v$(Scripts/version.sh)" HEAD)}"
echo "comparing the public API with $base"
swift package --scratch-path .build/api diagnose-api-breaking-changes "$base" --products "SwiftCoreWave"
