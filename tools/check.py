#!/usr/bin/env python3
"""Run edit-mode check scripts (build/selftest.luau, build/mapcheck.luau) in Studio.
Usage: check.py build/selftest.luau [more.luau ...]  Exits 1 unless every script's result ends in PASS."""
import pathlib, sys
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from push import luau
from playtest import value

bad = False
for f in sys.argv[1:]:
    v = value(luau(pathlib.Path(f).read_text()))
    print(f"{pathlib.Path(f).name}: {v}")
    bad = bad or not v.rstrip().endswith("PASS")
sys.exit(1 if bad else 0)
