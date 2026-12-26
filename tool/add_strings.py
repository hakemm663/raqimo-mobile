#!/usr/bin/env python3
"""Adds strings to both ARB files, safely when several people do it at once.

  python3 tool/add_strings.py strings.json

strings.json: {"key": {"en": "...", "ar": "...", "placeholders": {...}}}
A key that already exists with other text is an error, never overwritten.
"""
import fcntl
import json
import pathlib
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
new = json.loads(pathlib.Path(sys.argv[1]).read_text())

with open(pathlib.Path(tempfile.gettempdir()) / "raqimo_l10n.lock", "w") as lock:
    fcntl.flock(lock, fcntl.LOCK_EX)
    out = {}
    for lang in ("en", "ar"):
        path = ROOT / f"lib/l10n/app_{lang}.arb"
        arb = json.loads(path.read_text())
        for key, value in new.items():
            if arb.get(key, value[lang]) != value[lang]:
                sys.exit(f"{key} already exists in {lang} with other text")
            arb[key] = value[lang]
            if lang == "en" and "placeholders" in value:
                arb[f"@{key}"] = {"placeholders": value["placeholders"]}
        out[path] = json.dumps(arb, ensure_ascii=False, indent=2) + "\n"
    for path, text in out.items():
        path.write_text(text)
    subprocess.run(["flutter", "gen-l10n"], cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
print(f"{len(new)} strings in place")
