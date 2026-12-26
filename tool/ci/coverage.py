#!/usr/bin/env python3
"""Line coverage of the hand-written code; fails under the floor.

Generated texts (lib/l10n) are left out. Raise FLOOR when coverage grows.
"""
import os
import sys

FLOOR = 65.0

hit = found = 0
skip = False
for line in open(sys.argv[1], encoding="utf-8"):
    if line.startswith("SF:"):
        skip = "/l10n/" in line
    elif line.startswith("DA:") and not skip:
        found += 1
        hit += int(line.strip().split(",")[1]) > 0

share = 100 * hit / found
text = f"Line coverage: {share:.1f}% ({hit} of {found} lines), floor {FLOOR:.0f}%"
print(text)
if summary := os.environ.get("GITHUB_STEP_SUMMARY"):
    with open(summary, "a", encoding="utf-8") as f:
        f.write(f"### {text}\n")
sys.exit(share < FLOOR)
