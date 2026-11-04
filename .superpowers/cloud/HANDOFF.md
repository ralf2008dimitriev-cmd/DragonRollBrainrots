# Cloud shift handoff (written by the local session on the owner's Mac)

The local session updates this file. Read all of it before doing anything.

## The job
The owner ordered the whole map of the Roblox game remade "in the plaza way" (calm, natural, uncrowded,
hand-built from plain parts, each area in its own muted colours, no creatures, no gameplay change).
Hub: done. Now: worlds 1-5 (with their canyon walls), then the eggs.
Rules and context: docs/superpowers/specs/2026-10-29-map-plaza-design.md (spec),
.superpowers/recon/worlds-2026-10-29.md (survey of every world, random-stream traps, mapcheck lines),
build/map.luau (HUB section = the plaza way in code), src/ReplicatedStorage/Config.lua.

## What you cannot do in the cloud
Roblox Studio runs only on the owner's Mac. tools/push.py, tools/check.py and tools/playtest.py talk to
localhost:58741 and will not work here: do not run them, do not try to reach Studio, do not take screenshots.
So nothing you write is verified in-game. Write it so the local session can verify it fast.

## Where things stand (local session, 2026-11-04 16:05 UTC)
- A local design workflow (restarted 16:05 UTC after a short session limit; nothing written yet) is writing, into
  .superpowers/sdd/2026-10-30-worlds-plaza/design/:
  shared.md, world1.md ... world5.md, eggs.md (each critiqued by gameplay / plaza / build critics),
  then docs/superpowers/specs/2026-10-30-worlds-plaza-design.md, the plan
  docs/superpowers/plans/2026-10-30-worlds-plaza.md and the ledger .superpowers/sdd/2026-10-30-worlds-plaza/progress.md.
  Its exact prompts are in .superpowers/cloud/worlds-plaza-design-workflow.js (CTX, sharedPrompt, worldPrompt,
  eggsPrompt, CRITIC_LENSES, planPrompt, completenessPrompt). Ignore its "hub review" branch (needs Studio).
- After the plan exists, the local session builds one area at a time in Studio (Task 0 groundwork, worlds 1-5, eggs, cleanup).

## What you may do (in this order; stop at the first that applies)
1. If any design doc, the worlds spec, the plan or the ledger is missing or unfinished: finish it yourself,
   following the workflow's prompts step by step (you cannot run the Workflow tool: do each step in turn,
   including a quick self-critique per lens). Keep the formats the prompts ask for.
2. If the plan and ledger exist: take the first task in the ledger that is not complete and has no
   "cloud-written" line, and write its code changes (build/map.luau, build/mapcheck.luau, build/checks/*.luau,
   src/ as the task says) exactly as the plan specifies. You cannot run the checks: re-read your diff twice
   against the plan and the gameplay rules instead. Then add a ledger line:
   "Task N: cloud-written (claude/cloud-shift <short sha>), needs Studio verify: <what to run>".
   One task per shift at most, then go back to step 1 for anything left.
3. Otherwise: review the newest uncommitted-work diff (git diff 1e22762 origin/wip-snapshot) for bugs and
   write findings to .superpowers/cloud/review-<date>.md. Do not edit code for this.

## Never
- Change gameplay: path, gates, obstacle colliders, egg spots and sizes, rolling, plots, prices, prompts.
- Add animals or creatures of any kind (no statues, figures, skulls, bones, wings, snowmen, mascots).
- Touch the branches main, garden-plots, map-plaza or wip-snapshot. Push only claude/cloud-shift.
- Delete files you did not create this shift, rewrite history, or force-push.

## Report
Append to .superpowers/cloud/shift-log.md: start time, what you did, files changed, what the local session
must verify in Studio, and anything you were unsure of. Commit small and push often to claude/cloud-shift.
