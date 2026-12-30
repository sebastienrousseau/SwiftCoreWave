#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Follows the README as a new user would: puts its Install line in a fresh
# package, its Quick Start in that package's main.swift, then builds and runs.
#
# The version in the README is not published until this commit is released,
# so a SwiftPM mirror answers for this repository's URL with a local copy of
# the working tree, tagged with that version. The README text is used as is.
set -euo pipefail
cd "$(dirname "$0")/.."

module="SwiftCoreWave"
url="https://github.com/sebastienrousseau/SwiftCoreWave.git"
version="$(Scripts/version.sh)"
# One directory, reused: SwiftPM keys its caches on the path.
work="$PWD/.build/install-check"
run="$work/$(date +%s)-$$"
mkdir -p "$run/library" "$run/app/Sources/App" "$work/cache"

git ls-files -z | while IFS= read -r -d '' file; do
  if [ -f "$file" ]; then printf '%s\0' "$file"; fi
done | tar --null -T - -cf - | tar -xf - -C "$run/library"
git -C "$run/library" init -q
git -C "$run/library" add -A
git -C "$run/library" -c user.name=check -c user.email=check@localhost -c commit.gpgsign=false \
  commit -q --no-verify -m "Working tree of $module"
git -C "$run/library" -c tag.gpgsign=false tag "v$version"

python3 Scripts/readme-snippet.py "Install" "$url" > "$run/dependency"
python3 Scripts/readme-snippet.py "Quick Start" "import $module" > "$run/app/Sources/App/main.swift"

cat > "$run/app/Package.swift" <<PACKAGE
// swift-tools-version: 6.2
import PackageDescription
let package = Package(
  name: "App",
  platforms: [.macOS(.v14)],
  dependencies: [
$(grep -F "$url" "$run/dependency")
  ],
  targets: [
    .executableTarget(name: "App", dependencies: [.product(name: "$module", package: "SwiftCoreWave")])
  ]
)
PACKAGE

ln -sfn "$run" "$work/latest"
cd "$run/app"
swift package config set-mirror --original "$url" --mirror "file://$run/library"
swift run App
echo "ok: the README's Install and Quick Start build and run"
