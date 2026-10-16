#!/usr/bin/env python3
"""Run server-side check scripts inside a Studio playtest.
Usage: playtest.py build/checks/a.luau [more.luau ...]
Each check is a server snippet that must not yield (the bridge re-runs a call about every 0.5 s until it answers,
so a yielding snippet runs several times at once). It returns "PASS ...", "FAIL ..." or "WAIT ...": WAIT means
"not ready yet" and the same file runs again 1 s later, up to 60 times (for checks that poll background work).
Starts a playtest, waits for one player, runs the checks 3 s apart, ends the test. Exits 1 unless every check returns PASS."""
import json, pathlib, sys, time
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from push import call, luau


def value(raw):
    try:
        j = json.loads(raw)
    except ValueError:
        return "FAIL bridge: " + raw[:200]
    if j.get("success") is False or "error" in j:
        return "FAIL error: " + str(j.get("error", j))[:300]
    return str(j.get("returnValue"))


def main(files):
    call("start_playtest", {"mode": "play"})
    try:
        for _ in range(30):
            time.sleep(1)
            if value(luau('return #game:GetService("Players"):GetPlayers()', "server")) == "1":
                break
        else:
            print("FAIL no player joined within 30 s")
            return 1
        failed = False
        for i, f in enumerate(files):
            if i:
                time.sleep(3)
            code = pathlib.Path(f).read_text()
            v = value(luau(code, "server"))
            for _ in range(60):
                if not v.startswith("WAIT"):
                    break
                time.sleep(1)
                v = value(luau(code, "server"))
            else:
                v = "FAIL still waiting: " + v
            print(f"{pathlib.Path(f).name}: {v}")
            failed = failed or not v.startswith("PASS")  # anything else (nil, a stray string) is a failure too
        return 1 if failed else 0
    finally:
        try:
            luau('game:GetService("StudioTestService"):EndTest("playtest.py") return "ended"', "server")
        except Exception:
            pass  # the test is ending; the bridge may drop the reply
        time.sleep(3)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
