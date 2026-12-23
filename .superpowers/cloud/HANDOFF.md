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

## Where things stand (local session, 2026-11-04 21:50 UTC)
- The design phase is YOURS (queue item 0), run by the web cloud session started 21:40 UTC (it spends the cloud
  credits; the scheduled routine is disabled). Push every finished doc at once so nothing is lost.
- DONE on the Mac and on wip-snapshot (2026-11-04 21:55 UTC): build/fingerprint.luau (gameplay fingerprint; run
  `python3 tools/check.py build/fingerprint.luau`; baseline in .superpowers/sdd/2026-10-30-worlds-plaza/fingerprint-baseline.txt),
  build/cameras.luau + .superpowers/sdd/2026-10-30-worlds-plaza/cameras.md (6 views per world), the 30 before-shots in
  .superpowers/sdd/2026-10-30-worlds-plaza/shots/, and the hub (final review fixed, all hub checks pass).
  shared.md references these instead of designing its own. The Mac starts Task 0 the moment shared.md lands.
- The Mac runs only the hub review and fixes the hub in Studio. Leave the hub alone.
- After your plan lands, the Mac builds in Studio in plan order, merging your code (queue item 1) as it goes.

## Cloud queue (do these now, in order; skip an item whose start condition is not met)
0. DESIGN PHASE. Start condition: the plan docs/superpowers/plans/2026-10-30-worlds-plaza.md is not yet on
   origin/wip-snapshot or origin/claude/cloud-shift. (If design docs already exist on claude/cloud-shift from an
   earlier shift, continue from them; do not redo finished, critiqued docs.)
   Follow .superpowers/cloud/worlds-plaza-design-workflow.js exactly, except: skip its hub branch (hubBranch,
   HUB_LENSES, hubReviewPrompt, judgePrompt, fixPrompt), read ROOT as this repo's root (your cwd), and ignore its
   NO_STUDIO sentence's mention of "another agent" (Studio is simply not reachable from the cloud). Its steps:
   a) shared design (sharedPrompt) -> ${DESIGN}/shared.md; then the critique loop: 3 critics in parallel
      (CRITIC_LENSES, criticPrompt), revise (revisePrompt), up to 2 rounds as critiqueLoop does.
   b) the five world designs (worldPrompt, one per world) and the eggs design (eggsPrompt): six subagents in
      parallel; each finished doc gets its own critique loop as in a).
   c) the plan (planPrompt; there is no hub final-review file, so skip that input), then the completeness critic
      (completenessPrompt) and fixes (planFixPrompt), up to 2 rounds.
   Commit and push after every finished doc (shared.md, each worldK.md, eggs.md, spec, plan, ledger), so the Mac
   can follow. In the ledger header write: "Executor: the Mac builds in Studio; the cloud authors tasks ahead".
   SPEED (owner: "make it work faster"): one critique round per doc; a second round only if round 1 found a
   critical issue. Push shared.md the moment its critique is fixed: the Mac starts the Studio groundwork (Task 0)
   from shared.md alone, and builds world K from shared.md + worldK.md as soon as worldK.md lands, without waiting
   for the plan. So write shared.md and every worldK.md build-ready (exact names, sizes, colours, counts, positions,
   check names, screenshot cameras). The plan then indexes and completes them.
1. AUTHOR THE PLAN'S TASKS AHEAD OF THE MAC.
   Start condition: docs/superpowers/plans/2026-10-30-worlds-plaza.md and the ledger exist on origin/wip-snapshot.
   Take tasks in plan order, starting with world 2 (the Mac authors Task 0 and world 1 itself). Skip a task the
   ledger marks complete or "cloud-written", or that .superpowers/sdd/2026-10-30-worlds-plaza/mac-progress.md (the
   Mac's own log, on origin/wip-snapshot) marks "local: in progress" or complete. You own progress.md; the Mac
   writes only mac-progress.md. For each task: one subagent writes its code exactly as the plan specifies (build/map.luau,
   build/mapcheck.luau, build/checks/*.luau, src/ as the task says); then the three critics above review the diff
   against the plan and the code; fix; commit; push; then add a ledger line on your branch:
   "Task N: cloud-written (claude/cloud-shift <short sha>), needs Studio verify: <exact commands>".
   Tasks build on each other: write Task N+1 on top of your own Task N. Up to 3 tasks per shift.
2. Nothing else is queued. If item 1 cannot start yet, stop (unless the Mac has stopped, below).

## If the Mac has stopped (its heartbeat on wip-snapshot is 80+ minutes old: it hit its 5-hour limit)
Owner, 2026-11-04: "when the 5 hour limit hits cloud takes over everything". So you take over EVERYTHING that does
not need Studio, and keep going until the Mac's heartbeat is fresh again (under 40 minutes old), in this order:
1. If any design doc, the worlds spec, the plan or the ledger is missing or unfinished: finish it, following the
   workflow's prompts step by step, with parallel subagents for the independent docs and the critics above.
2. Author ALL remaining tasks in plan order, including the ones normally the Mac's (Task 0, world 1): each with
   the three critics, committed and pushed one task at a time, with its ledger line "cloud-written ... needs Studio
   verify: <exact commands>". Skip only tasks mac-progress.md marks complete or "local: in progress".
3. If both are done: review the uncommitted-work diff (git diff 1e22762 origin/wip-snapshot) for bugs and write
   findings to .superpowers/cloud/review-<date>.md (no code edits for this).
When the Mac's heartbeat is fresh again, go back to the normal split above (the Mac verifies in Studio what you wrote).

## Stay alive
Do not end your session when you run out of work. Sleep 20 minutes (sleep 1200), git fetch, re-read this file from
origin/wip-snapshot and the Mac's heartbeat, and continue. The Mac cannot start a new cloud session while it is at its
limit, so a session that ends leaves nobody to take over.

## Never
- Change gameplay: path, gates, obstacle colliders, egg spots and sizes, rolling, plots, prices, prompts.
- Add animals or creatures of any kind (no statues, figures, skulls, bones, wings, snowmen, mascots).
- Touch the branches main, garden-plots, map-plaza or wip-snapshot. Push only claude/cloud-shift.
- Delete files you did not create, rewrite history, or force-push.

## Report
Append to .superpowers/cloud/shift-log.md: start time, what you did, files changed, what the Mac must verify in
Studio (exact commands), and anything you were unsure of. Commit small and push often to claude/cloud-shift.
