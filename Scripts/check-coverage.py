#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Fail when tests cover less of Sources/ than the floor.

Reads the report `swift test --enable-code-coverage` writes, so it works the
same on macOS and Linux.

Usage: Scripts/check-coverage.py <floor-percent>
"""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

SOURCES = str(Path(__file__).resolve().parent.parent / "Sources") + "/"


def main(argv: list[str]) -> int:
    """Entry point."""
    floor = float(argv[0])
    command = ["swift", "test", "--show-codecov-path"]
    report = subprocess.run(command, check=True, capture_output=True, text=True).stdout.strip()
    files = json.loads(Path(report).read_text(encoding="utf-8"))["data"][0]["files"]
    ours = [entry for entry in files if entry["filename"].startswith(SOURCES)]
    failed = not ours
    for metric in ("functions", "lines"):
        count = sum(entry["summary"][metric]["count"] for entry in ours)
        covered = sum(entry["summary"][metric]["covered"] for entry in ours)
        share = 100 * covered / count if count else 0.0
        print(f"{metric}: {covered}/{count} = {share:.2f}% (floor {floor:g}%)")
        failed = failed or share < floor
    for entry in ours:
        lines = entry["summary"]["lines"]
        if lines["covered"] < lines["count"]:
            print(f"  {entry['filename'].removeprefix(SOURCES)}: {lines['covered']}/{lines['count']} lines")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
