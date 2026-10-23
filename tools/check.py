#!/usr/bin/env python3
"""Run edit-mode check scripts (build/selftest.luau, build/mapcheck.luau) in Studio.
Usage: check.py build/selftest.luau [more.luau ...]  Exits 1 unless the last line of every script's result starts with PASS.
A line "--@include <path>" is replaced by that file's text (build/modelstest.luau runs models.luau in a sandbox).
A result starting with WAIT (work still running in the background, e.g. build/audiocheck.luau) runs the same script
again 1 s later, up to 60 times."""
import pathlib, re, sys, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from push import luau
from playtest import value

bad = False
for f in sys.argv[1:]:
    code = re.sub(r"^--@include (\S+)$", lambda m: pathlib.Path(m[1]).read_text(), pathlib.Path(f).read_text(), flags=re.M)
    v = value(luau(code))
    for _ in range(60):
        if not v.startswith("WAIT"):
            break
        time.sleep(1)
        v = value(luau(code))
    print(f"{pathlib.Path(f).name}: {v}")
    bad = bad or not v.rstrip().splitlines()[-1].startswith("PASS")
sys.exit(1 if bad else 0)
