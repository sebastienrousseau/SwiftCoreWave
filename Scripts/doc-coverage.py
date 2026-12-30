#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Fail when a public symbol of the module has no documentation comment.

Reads the symbol graph the Swift compiler writes (Scripts/build-docs.sh makes
it). Members the compiler synthesises, and members that only satisfy a protocol
whose requirement is already documented, have nothing to document here.

Usage: Scripts/doc-coverage.py <symbol-graph-dir> <module>
"""

from __future__ import annotations

import json
import sys
from pathlib import Path


def is_documented(symbol: dict) -> bool:
    """True when the source holds a non-empty comment for the symbol."""
    lines = symbol.get("docComment", {}).get("lines", [])
    return any(line.get("text", "").strip() for line in lines)


def implementations(graph: dict) -> set[str]:
    """Symbols that fulfil a protocol requirement or override a member."""
    kinds = {"defaultImplementationOf", "overrides"}
    return {r["source"] for r in graph["relationships"] if r["kind"] in kinds or r.get("sourceOrigin")}


def undocumented(graph: dict) -> list[str]:
    """`file:line kind path` for each undocumented symbol written by hand."""
    skip = implementations(graph)
    found = []
    for symbol in graph["symbols"]:
        location = symbol.get("location")
        if symbol["identifier"]["precise"] in skip or not location or is_documented(symbol):
            continue
        name = Path(location["uri"]).name
        line = location["position"]["line"] + 1
        found.append(f"{name}:{line} {symbol['kind']['displayName']} {'.'.join(symbol['pathComponents'])}")
    return sorted(found)


def main(argv: list[str]) -> int:
    """Entry point."""
    directory, module = Path(argv[0]), argv[1]
    paths = sorted([*directory.glob(f"{module}.symbols.json"), *directory.glob(f"{module}@*.symbols.json")])
    if not paths:
        print(f"no symbol graph for {module} in {directory}")
        return 1
    missing = []
    total = 0
    for path in paths:
        graph = json.loads(path.read_text(encoding="utf-8"))
        total += len(graph["symbols"])
        missing += undocumented(graph)
    for entry in missing:
        print(f"undocumented: {entry}")
    print(f"{module}: {total} public symbols, {len(missing)} undocumented")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
