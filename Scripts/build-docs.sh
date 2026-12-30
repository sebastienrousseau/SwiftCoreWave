#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Builds the DocC reference with every warning an error, after checking that
# every public symbol has a comment. Output: .build/docs/site.
#
# DocC ships with Xcode and with the Linux toolchain, not with the macOS
# Command Line Tools: without it this script checks the comments, then fails.
set -euo pipefail
cd "$(dirname "$0")/.."

module="SwiftCoreWave"
site="SwiftCoreWave"
work=".build/docs"
graphs="$PWD/$work/graphs"
mkdir -p "$graphs"

# A scratch path of its own: the compiler writes symbol graphs only for the
# modules it compiles, so graphs and build products have to live together.
swift build --scratch-path "$work/build" --target "$module" \
  -Xswiftc -emit-symbol-graph \
  -Xswiftc -emit-symbol-graph-dir -Xswiftc "$graphs"
python3 Scripts/doc-coverage.py "$graphs" "$module"

# Only this module's graphs: dependencies publish their own reference.
mkdir -p "$work/module"
cp "$graphs/$module".symbols.json "$work/module/"
find "$graphs" -name "$module@*.symbols.json" -exec cp {} "$work/module/" \;

docc="$(command -v docc || xcrun --find docc 2>/dev/null || true)"
if [ -z "$docc" ]; then
  echo "docc not found: install Xcode or a swift.org toolchain" >&2
  exit 1
fi
"$docc" convert "Sources/$module/$module.docc" \
  --additional-symbol-graph-dir "$work/module" \
  --fallback-display-name "$module" \
  --fallback-bundle-identifier "com.sebastienrousseau.$module" \
  --warnings-as-errors \
  --transform-for-static-hosting \
  --hosting-base-path "$site" \
  --output-path "$work/site"

# DocC leaves the root empty; send readers to the module page.
entry="documentation/$(printf '%s' "$module" | tr '[:upper:]' '[:lower:]')/"
printf '<!doctype html><html lang="en"><meta charset="utf-8"><title>%s</title><meta http-equiv="refresh" content="0; url=%s"><p><a href="%s">%s reference</a></p></html>\n' \
  "$module" "$entry" "$entry" "$module" > "$work/site/index.html"
echo "documentation built in $work/site"
