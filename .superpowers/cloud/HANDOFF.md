# Cloud handoff (written by the local session on the owner's Mac)

The local session updates this file. Read all of it before doing anything.

## The job
The owner ordered the whole map of the Roblox game remade "in the plaza way" (calm, natural, uncrowded,
hand-built from plain parts, each area in its own muted colours, no creatures, no gameplay change).
Hub: done. Now: worlds 1-5 (with their canyon walls), then the eggs.
Rules and context: docs/superpowers/specs/2026-10-29-map-plaza-design.md (spec),
.superpowers/recon/worlds-2026-10-29.md (survey of every world, random-stream traps, mapcheck lines),
build/map.luau (HUB section = the plaza way in code), src/ReplicatedStorage/Config.lua.

## Who does what
- The Mac (local session) does everything that needs Roblox Studio: building in Studio, mapcheck, playtests,
  screenshots, fixing what Studio shows, and merging your branch.
- You (cloud) do the rest, in parallel with the Mac, even while it is active: design, plans, code authoring
  for tasks ahead of the Mac, and reviews. The owner wants the cloud credits used, so do real work.
- tools/push.py, tools/check.py and tools/playtest.py talk to Studio on localhost:58741: never run them, never
  try to reach Studio, never take screenshots. Nothing you write is verified in-game until the Mac runs it, so
  write it to be verified fast and say exactly what to run.

## How to work (the same way as the local session: ultracode)
Split each job into independent pieces and run them as parallel subagents (Agent/Task tool). Give every result
a separate critic pass before you push it: three critics in parallel with the lenses GAMEPLAY (nothing that
collides, is touched or queried; nothing in walk/roll zones; no change to colliders, egg spots, gates, path,
plots, random streams), PLAZA (calm, uncrowded, muted, hand-built, no creatures, matches the hub) and BUILD
(helpers exist and are defined before use, Util motions exist, part budgets, studs/material rules, every
mapcheck line that would break is replaced). Fix every critical and important finding, then commit and push.
Stay in your turn until every subagent has returned.

## Where things stand (local session, 2026-11-04 16:15 UTC)
- The Mac is running the design workflow (gameplay / plaza / build critics on every doc). It writes
  .superpowers/sdd/2026-10-30-worlds-plaza/design/shared.md, world1.md ... world5.md, eggs.md, then
  docs/superpowers/specs/2026-10-30-worlds-plaza-design.md, the plan docs/superpowers/plans/2026-10-30-worlds-plaza.md
  and the ledger .superpowers/sdd/2026-10-30-worlds-plaza/progress.md. Its prompts:
  .superpowers/cloud/worlds-plaza-design-workflow.js. Expected done around 18:30-19:00 UTC.
- The Mac also runs a hub review and fixes the hub in Studio. Leave the hub alone.

## Cloud queue (do these now, in order; skip an item whose start condition is not met)
1. AUTHOR THE PLAN'S TASKS AHEAD OF THE MAC.
   Start condition: docs/superpowers/plans/2026-10-30-worlds-plaza.md and the ledger exist on origin/wip-snapshot.
   Take tasks in plan order (Task 0 first). Skip a task the ledger marks complete, "cloud-written" or
   "local: in progress". For each task: one subagent writes its code exactly as the plan specifies (build/map.luau,
   build/mapcheck.luau, build/checks/*.luau, src/ as the task says); then the three critics above review the diff
   against the plan and the code; fix; commit; push; then add a ledger line on your branch:
   "Task N: cloud-written (claude/cloud-shift <short sha>), needs Studio verify: <exact commands>".
   Tasks build on each other: write Task N+1 on top of your own Task N. Up to 3 tasks per shift.
2. Nothing else is queued. If item 1 cannot start yet, stop (unless the Mac has stopped, below).

## If the Mac has stopped (its heartbeat on wip-snapshot is 80+ minutes old)
Then also take over its non-Studio work, in this order:
1. If any design doc, the worlds spec, the plan or the ledger is missing or unfinished: finish it, following the
   workflow's prompts step by step, with parallel subagents for the independent docs and the critics above.
2. Then the cloud queue.
3. If both are done: review the uncommitted-work diff (git diff 1e22762 origin/wip-snapshot) for bugs and write
   findings to .superpowers/cloud/review-<date>.md (no code edits for this).

## Never
- Change gameplay: path, gates, obstacle colliders, egg spots and sizes, rolling, plots, prices, prompts.
- Add animals or creatures of any kind (no statues, figures, skulls, bones, wings, snowmen, mascots).
- Touch the branches main, garden-plots, map-plaza or wip-snapshot. Push only claude/cloud-shift.
- Delete files you did not create, rewrite history, or force-push.

## Report
Append to .superpowers/cloud/shift-log.md: start time, what you did, files changed, what the Mac must verify in
Studio (exact commands), and anything you were unsure of. Commit small and push often to claude/cloud-shift.
