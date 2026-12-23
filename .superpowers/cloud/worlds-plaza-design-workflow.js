export const meta = {
  name: 'worlds-plaza-design',
  description: 'Design worlds 1-5, canyon walls and eggs in the Plaza way, critique them, write the plan; review and fix the hub alongside',
  phases: [
    { title: 'Shared', detail: 'shared framework: rollout, gameplay pinning, shared Plaza builders, checks, screenshot protocol; critiqued' },
    { title: 'Hub review', detail: '3 lenses, judge, then one agent fixes in Studio' },
    { title: 'Worlds', detail: 'one designer per world + eggs' },
    { title: 'Critique', detail: 'gameplay / plaza / build critics, revise, up to 2 rounds' },
    { title: 'Plan', detail: 'worlds spec + plan + ledger, completeness critic, fix' },
  ],
}

const ROOT = '/Users/appletest/RobloxProjects/DragonRollBrainrots'
const DESIGN = ROOT + '/.superpowers/sdd/2026-10-30-worlds-plaza/design'
const HUBDIR = ROOT + '/.superpowers/sdd/2026-10-29-hub-plaza'

const CTX = `Project: Roblox game "Dragon Roll Brainrots" at ${ROOT} (git branch map-plaza with uncommitted work: never commit, never stash, reset or check out files).
The owner ordered the WHOLE MAP remade "in the plaza way". The hub is already rebuilt in the Plaza style. Now: the five worlds (1 Grassy Base, 2 Pine Forest, 3 Frozen Cliffs, 4 Volcano Ridge, 5 Sky Peak) with their canyon walls, and the eggs. One area at a time, built straight in Studio, screenshots to the owner after each area.
Read first:
- Spec (rules, anti-goals, constraints): docs/superpowers/specs/2026-10-29-map-plaza-design.md
- Survey of what each world has today (line numbers, random-stream traps, mapcheck lines, crowding knobs): .superpowers/recon/worlds-2026-10-29.md. Before-screenshots: .superpowers/recon/shots/world1-before.png ... world5-before.png (view with Read).
- The Plaza way in code: build/map.luau HUB section (search "---------------------------------------------------------------- HUB": PZ palette, disc, plazaFaces, plazaBoard, stick, walk, hubTree) and the TREADMILLS section; the hub mockup docs/superpowers/specs/2026-10-29-hub-plaza-mockup.js; hub screenshots ${HUBDIR}/shots/hub-1-spawn-to-treadmills.png, hub-2-canyon-mouth.png, hub-3-above.png.
- Data and runtime: src/ReplicatedStorage/Config.lua (Config.Themes, Config.Worlds, Config.Map), src/ReplicatedStorage/Util.lua (TrackY, TrackFrame, WorldAt, Motion, Glow), src/StarterPlayer/StarterPlayerScripts/Life.client.lua.
- Checks: build/mapcheck.luau (edit mode), build/checks/*.luau (playtest), build/fingerprint.luau. Tools: tools/push.py, tools/check.py, tools/playtest.py.
Geometry: zone k runs from z0 = -70 - 280*(k-1) (downhill edge) to z0 - 280 (uphill edge): W1 -70..-350, W2 -350..-630, W3 -630..-910, W4 -910..-1190, W5 -1190..-1470 (summit). Floor height Util.TrackY(z) (slope ~12.1 deg, +60 per zone). Speed gates at z -350, -630, -910, -1190. Path floor 220 wide; playable half-width 95; canyon walls at x = +-110; wall tops at TrackY(z)+70.
The Plaza way, in short: calm, natural and uncrowded; fewer but well-made pieces hand-built from plain parts (like the plots and the hub, not Blender voxel props); open ground; gentle movement through Life tags (Lively + Motion, Glow); each area in its own muted palette; signs are cream boards with walnut letters and a short red dash on timber or stone (plazaFaces); no creatures of any kind (no animals, statues, figures, mascots, skulls, bones, wings, snowmen, brainrot clones); nothing where players walk or eggs roll; no gameplay change (path, gates, obstacle colliders, egg spots, egg sizes, rolling, plots, prices, prompts stay); light enough for phones.
Write documents in plain, clear English: short sentences, concrete numbers, exact code names.`

const NO_STUDIO = `Do NOT call any robloxstudio tool and do NOT run tools/push.py, tools/check.py or tools/playtest.py: another agent is using Studio. Read code and images only.`

const WORLDS = [
  { k: 1, key: 'w1', name: 'Grassy Base', z0: -70, sig: 'grass and flowers; today bushes, flowers, mushrooms, fences, a windmill, vines on the walls, water falls, HobbitDoor and Balcony builds, pollen, falling petals' },
  { k: 2, key: 'w2', name: 'Pine Forest', z0: -350, sig: 'pines and timber; today pines, stumps, log piles, mushrooms, a campfire, lanterns on the walls, roots, water falls, MineEntrance and LogCabin builds, fireflies, falling leaves' },
  { k: 3, key: 'w3', name: 'Frozen Cliffs', z0: -630, sig: 'snow and ice; today snow piles, ice crystals, snowmen (creature: must go), an igloo, crystal walls, a frozen fall, IceCave and FrozenBrainrot (creature: must go) builds, snow, sliding ice blocks' },
  { k: 4, key: 'w4', name: 'Volcano Ridge', z0: -910, sig: 'dark rock and lava; today lava streams, pools and crust plates, obsidian, smoking vents, glowing veins, a lava fall, LairGate (dragon-lair theme: rework) and DragonSkull (creature remains: must go) builds, embers, falling ash, rolling boulders' },
  { k: 5, key: 'w5', name: 'Sky Peak', z0: -1190, sig: 'white stone and gold at the summit; today clouds, floating islands, stars, a rainbow, sky beams, marble pillars, a light fall, TempleFront and GoldWings (wings: must go) builds, sparkles, rolling boulders' },
]

const SHARED_SCHEMA = { type: 'object', properties: { doc_path: { type: 'string' }, summary: { type: 'string' }, decisions: { type: 'array', items: { type: 'string' } } }, required: ['doc_path', 'summary', 'decisions'] }
const DESIGN_SCHEMA = { type: 'object', properties: { doc_path: { type: 'string' }, summary: { type: 'string' }, part_estimate: { type: 'number' }, removed: { type: 'array', items: { type: 'string' } } }, required: ['doc_path', 'summary', 'part_estimate', 'removed'] }
const ISSUE = { type: 'object', properties: { severity: { type: 'string', enum: ['critical', 'important', 'minor'] }, issue: { type: 'string' }, fix: { type: 'string' } }, required: ['severity', 'issue', 'fix'] }
const CRITIC_SCHEMA = { type: 'object', properties: { verdict: { type: 'string', enum: ['ok', 'revise'] }, issues: { type: 'array', items: ISSUE } }, required: ['verdict', 'issues'] }
const REVISE_SCHEMA = { type: 'object', properties: { changes: { type: 'array', items: { type: 'string' } } }, required: ['changes'] }
const FINDINGS_SCHEMA = { type: 'object', properties: { findings: { type: 'array', items: { type: 'object', properties: { severity: { type: 'string', enum: ['critical', 'important', 'minor'] }, file: { type: 'string' }, line: { type: 'number' }, issue: { type: 'string' }, fix: { type: 'string' } }, required: ['severity', 'file', 'issue', 'fix'] } } }, required: ['findings'] }
const JUDGE_SCHEMA = { type: 'object', properties: { doc_path: { type: 'string' }, confirmed: { type: 'array', items: ISSUE }, rejected: { type: 'number' } }, required: ['doc_path', 'confirmed', 'rejected'] }
const FIX_SCHEMA = { type: 'object', properties: { fixed: { type: 'array', items: { type: 'string' } }, skipped: { type: 'array', items: { type: 'string' } }, tests: { type: 'string' }, shots: { type: 'array', items: { type: 'string' } } }, required: ['fixed', 'skipped', 'tests', 'shots'] }
const PLAN_SCHEMA = { type: 'object', properties: { plan_path: { type: 'string' }, spec_path: { type: 'string' }, ledger_path: { type: 'string' }, tasks: { type: 'array', items: { type: 'string' } }, summary: { type: 'string' } }, required: ['plan_path', 'spec_path', 'ledger_path', 'tasks', 'summary'] }
const GAPS_SCHEMA = { type: 'object', properties: { gaps: { type: 'array', items: { type: 'object', properties: { severity: { type: 'string', enum: ['critical', 'important', 'minor'] }, gap: { type: 'string' }, where: { type: 'string' } }, required: ['severity', 'gap', 'where'] } } }, required: ['gaps'] }

const CRITIC_LENSES = [
  { key: 'gameplay', text: `GAMEPLAY. Anything that could collide, be touched or be hit by queries (rays, the egg jump counts any queryable part under the ball); anything new inside walk/roll zones (over the floor at |x| <= 95, 15 studs either side of each gate, the bottom 45 studs of zone 1 (hatch), sweeper tracks, near egg spots); any change to obstacle colliders, egg spots, gates, the path, plots or the canyon wall colliders (random-stream traps: rng seed 7 is drawn by rockColor; drng seed 11 is shared by dressing, obstacle looks and the canyon cliffs; landmark hitboxes come from the Blender prop's bounding box; egg spots depend on colliders); tags and attributes scripts rely on (grep src/: Rolling.lua, Obstacles.lua, Movement.client, Falls.client, Music.client, Life.client, Detail.client).` },
  { key: 'plaza', text: `PLAZA FIDELITY. The Plaza way and the spec's anti-goals: crowding (count pieces per 100 studs of path and compare with the hub shots), loud or saturated colour, Neon overuse, any creature or creature remains, carnival/sports/camp theming, whether the world keeps its identity, whether it matches the hub's materials, signs and finish, and consistency with the other worlds.` },
  { key: 'build', text: `BUILDABILITY. Feasibility in this codebase: helper availability and order in build/map.luau, Life motions that exist (Util.Motion), part budgets (count them), the studs/material rules (mapcheck: only SmoothPlastic, Plastic, Neon, Glass, ForceField; stud textures < 6000), every mapcheck line that would break and whether the design replaces it, the one-area-at-a-time rollout switch, phone performance, and whether every piece is specified well enough to build without guessing (sizes, colours, counts, positions).` },
]

const criticPrompt = (lens, doc) => `${CTX}
${NO_STUDIO}
You are a critic with ONE lens: ${lens.text}
Review the design ${doc}${doc.endsWith('shared.md') ? '' : ` (it builds on ${DESIGN}/shared.md)`} against the code and the spec. Read the code you need to verify its claims (survey line numbers may have drifted). Be skeptical: a claim you cannot verify is an issue. Report only problems inside your lens.
Return verdict 'ok' only if you found no critical or important issue. Each issue: severity, what is wrong (with evidence: file:line or quote), and a concrete fix.`

const revisePrompt = (doc, issues) => `${CTX}
${NO_STUDIO}
Revise ${doc} in place to resolve these critic issues. Fix every critical and important one, and minor ones where cheap. Where a critic is wrong, keep the design and add a line "Ruling: <why>" in the doc. Keep the doc self-contained and consistent (update counts, budgets and check lists you affect).
Issues (JSON): ${JSON.stringify(issues)}
Return the list of changes you made.`

async function critiqueLoop(doc, key) {
  for (let round = 1; round <= 2; round++) {
    const crits = (await parallel(CRITIC_LENSES.map(l => () =>
      agent(criticPrompt(l, doc), { label: `critic:${key}:${l.key}:r${round}`, phase: 'Critique', schema: CRITIC_SCHEMA })))).filter(Boolean)
    const all = crits.flatMap(c => c.issues || [])
    const serious = all.filter(i => i.severity !== 'minor')
    const toFix = round === 1 ? all : serious
    log(`${key} round ${round}: ${serious.length} serious, ${all.length - serious.length} minor`)
    if (!toFix.length) break
    await agent(revisePrompt(doc, toFix), { label: `revise:${key}:r${round}`, phase: 'Critique', schema: REVISE_SCHEMA })
    if (!serious.length) break
  }
  return doc
}

const sharedPrompt = `${CTX}
${NO_STUDIO}
Your job: design the SHARED framework every world task will use, and write it to ${DESIGN}/shared.md (mkdir -p the folder). World designers build on it, so decide; do not leave options open.
Decide and specify:
1. Rollout one area at a time with all tests green at every step: how build/map.luau and build/mapcheck.luau switch a world from its old build to its Plaza build (e.g. one value both read), and how the old code and old checks are deleted at the end.
2. Gameplay pinning: guarantee that obstacle colliders, egg spots and sizes, gates, the path, plots and the canyon wall colliders do not move while the looks change. Study the survey's random-stream traps (rng seed 7 drawn by rockColor; drng seed 11 shared by level dressing, obstacle looks and the canyon cliffs; landmark hitboxes from the Blender prop's bounding box; egg spots depend on colliders via clearSpot). Give the exact technique (keep legacy draws in place, dedicated new streams for new looks, keep legacy props only as sizing templates, frozen tables, etc.) and a gameplay fingerprint (build/fingerprint.luau today lists stale folders Mountain/Track/Decor: say what it must cover: Path, obstacle colliders, eggs (position + size), gates, TrackWall/Cliff colliders, WallGrass, Plots) with a baseline taken before any change and compared after each area. If anything gameplay-relevant may change (e.g. cliff collider tilt), say exactly what and why it is safe, or forbid it.
3. Where the shared Plaza helpers live: the world sections of map.luau run BEFORE the HUB section that defines PZ, disc, plazaFaces, plazaBoard, stick; say how to make them available to the worlds (moved up unchanged) without changing the hub's build.
4. The Plaza treatment of what every world has: the LEVEL sign and its support (today a Banner 90x16 hung 50 up from a 230-long SignBeam across the canyon; mapcheck 512-540), the speed gate's surroundings (the Gate parts are gameplay: ForceField, colours set by Movement.client: do not change them), the egg-odds board, the finish line (a Neon strip at the canyon mouth), path-edge and wall-top dressing (today ~50 Blender voxel decor per world), particles, sky clouds, fallers, cover/footing round obstacles, pebbles, obstacle looks (Rock, Log, Tree, Giant, Landmark, RollingBoulder, IceBlock, and the themed food variants Rock_Meatball, Rock_CoffeeCup, Log_Baguette, Boulder_Pizza), canyon walls (cliff chunks, strata, features, ledges, wall grass and edges), cascades, the two wall builds per world, and the hub's own walls (vines and floating grass ledges today). For each: what the Plaza version is, which helpers build it, counts and spacing (fewer and better), what moves and glows, what is removed. Decide whether obstacle looks are rebuilt hand-built or kept, and why.
5. Palette rules per world (muted versions of each identity) and whether Config.Themes values change (Grass and Soil are pinned by mapcheck: survey lines 50, 204, 451-487); keep the hub-to-world-1 seam clean.
6. Budgets: max BaseParts per world (every folder that belongs to it) and for the walls; stud texture limit.
7. The mapcheck plan: which existing checks (the survey lists them) are replaced per world, which new shared checks exist (walk/roll zones for the worlds, gate clearance 15 studs, hatch zone, decor flags, creature ban by name list, budget), and how a world's checks switch on with its rollout.
8. The screenshot protocol for each area: 6 named views per world as Lua CFrame.lookAt(Vector3.new(...), Vector3.new(...)) using zone coordinates (from the zone's foot looking uphill, from its top looking downhill, from above, the sign/gate close-up, a wall build close-up, an egg spot), saved to .superpowers/sdd/2026-10-30-worlds-plaza/shots/worldK-<view>.png, plus the before/after pairing with .superpowers/recon/shots/worldK-before.png (record that shot's camera if you can infer it).
9. The order of work inside a world task and the definition of done for an area (checks green, fingerprint equal, budget met, screenshots taken and looked at).
Return the structured summary.`

const worldPrompt = w => `${CTX}
${NO_STUDIO}
Read the shared framework ${DESIGN}/shared.md first and follow it exactly.
Your job: design WORLD ${w.k}, ${w.name}, in the Plaza way, and write it to ${DESIGN}/world${w.k}.md. Its identity: ${w.sig}. Keep the identity, calm everything else: fewer, better, hand-built pieces; muted palette; open ground; gentle motion. Zone ${w.k} runs z ${w.z0} to ${w.z0 - 280}. View its before-shot .superpowers/recon/shots/world${w.k}-before.png and the hub shots.
Specify with concrete sizes, RGB colours, counts, positions and part estimates:
- the LEVEL sign and its support, the gate surroundings, the odds board;
- path-edge and wall-top dressing: each kind of piece as a list of parts;
- the look of every obstacle kind present in this world (incl. landmark, giant, themed variants), sized to the existing colliders, and its cover/footing;
- the wall treatment (feature, strata, ledges, wall grass), the cascade, the two wall builds (replace anything creature-like or dragon-themed with something hand-built that fits the world);
- particles, sky clouds, fallers, every motion and glow (Life tags), the sounds kept;
- what is removed (by name), the BasePart budget, the new mapcheck lines (name + what they assert) and the screenshots that prove the result.
End with "Why it is calmer than before" (compare with the before-shot).
Return the structured summary.`

const eggsPrompt = `${CTX}
${NO_STUDIO}
Read the shared framework ${DESIGN}/shared.md first.
Your job: design the EGGS in the Plaza way and write ${DESIGN}/eggs.md:
(a) egg spots and labels on the path in every world (today the egg model itself stands on the path; its PrimaryPart has tag EggPedestal, attributes World and Size, a ProximityPrompt (0.3 s hold, 8 studs) and a BillboardGui label: map.luau EGGS section, search "Six eggs per zone");
(b) the five egg models (ReplicatedStorage.Models.Eggs: Egg_Grassy, Egg_Forest, Egg_Ice, Egg_Lava, Egg_Celestial; made in Blender, rigged by build/models.luau; checked by build/egglook.luau);
(c) the rolling egg's look (EggLook.Dress uses the same model: find it under src/).
Keep sizes (confirm Small/Medium/Large in code), prompts, tags, the Hover motion (mapcheck wants exactly 6 Hover per zone) and rolling physics untouched. Decide how the models are made: hand-built from parts by a new edit-mode build script (preferred if it can look good and pass the studs/material rules), or Blender (assets/blender/*.py, then File > Import 3D driven by osascript: fragile). Specify each egg's construction, palette per world, details, the label style (Plaza: cream panel, walnut letters), the spot (a low non-colliding pad), part counts, the checks to change or add, and the screenshots. The eggs task runs after all five worlds.
Return the structured summary.`

const HUB_LENSES = [
  { key: 'hooks', text: `HOOKS AND PLAY: every hook the spec lists (ShopStand + "Open Shop" prompt, MutationMachine + "Use Machine", MachineCore, MachineRing + BaseCF, Treadmill Tier/SpeedPerSecond, SpawnLocation) and the scripts that read them (grep src/); walk zones; what players can walk into or get stuck on; whether hubwalk/machine/train checks could pass while broken.` },
  { key: 'look', text: `LOOK: fidelity to the spec and mockup from the screenshots and code: sizes, colours, what is missing or extra, what reads loud (the machine core's PointLight 200,100,255 brightness 3 range 20 tints the dais and panel pink in the shots: the mockup calls the core "the one bright thing"; is this too much?), sign legibility, anything floating or clipping.` },
  { key: 'code', text: `CODE: correctness and quality of the Luau: helper use, magic numbers vs spec values, dead code left from the old hub (Blender shop/machine/treadmill paths, old signs), part count vs the 800 budget, studs/material rules, anything that breaks re-running the build.` },
]

const hubReviewPrompt = lens => `You review the HUB part of an uncommitted change in ${ROOT} (branch map-plaza).
${NO_STUDIO} Never commit or change git state.
The hub was rebuilt in the Plaza style per docs/superpowers/plans/2026-10-29-hub-plaza.md and the spec docs/superpowers/specs/2026-10-29-map-plaza-design.md (sections "The hub" and "Walk zones"); the mockup is docs/superpowers/specs/2026-10-29-hub-plaza-mockup.js; the ledger with rulings is ${HUBDIR}/progress.md (its rulings are decided: do not re-raise them). The change: \`git diff 1e22762 -- build/map.luau build/mapcheck.luau\` plus build/checks/hubwalk.luau: review the HUB and TREADMILLS sections and the hub checks. The garden-plots part of the same diff (PLOTS, coins, rollcam) was reviewed before: ignore it unless the hub broke it. The canyon walls are redone later by the worlds work: ignore them. Screenshots: ${HUBDIR}/shots/hub-1-spawn-to-treadmills.png, hub-2-canyon-mouth.png, hub-3-above.png (view with Read).
Your lens: ${lens.text}
Report only real problems, each with evidence (file:line) and a concrete fix.`

const judgePrompt = findings => `Verify these hub review findings one by one against the code (and the screenshots in ${HUBDIR}/shots) in ${ROOT}.
${NO_STUDIO} Never change git state.
Reject anything not real, already ruled in ${HUBDIR}/progress.md, outside the hub, or about the canyon walls (the worlds work redoes them). Merge duplicates. For each confirmed finding give the exact fix (file, what to change, values). Write ${HUBDIR}/final-review.md: confirmed findings with fixes, then rejected ones with a one-line reason each.
Findings (JSON): ${JSON.stringify(findings)}
Return the structured result.`

const fixPrompt = `You fix the confirmed hub review findings in ${ROOT} (branch map-plaza; never commit or change git state).
Read ${HUBDIR}/final-review.md and the Global Constraints of docs/superpowers/plans/2026-10-29-hub-plaza.md. Fix every confirmed finding (critical and important first, minor when cheap), only in the hub: the HUB and TREADMILLS sections of build/map.luau, the hub checks in build/mapcheck.luau, build/checks/hubwalk.luau. Do not touch the canyon walls, the worlds, the plots or the eggs.
You are the only agent using Roblox Studio now. Studio facts:
- Rebuild the map: \`cd ${ROOT} && python3 tools/push.py build/map.luau\` (rebuilds Map + Plots). The first call after a rebuild often times out; then run \`sh ${HUBDIR}/wait_studio.sh\`.
- Edit-mode check: \`python3 tools/check.py build/mapcheck.luau\` (PASS or the first FAIL). Playtests: \`python3 tools/playtest.py build/checks/<name>.luau\` for smoke, train, machine and hubwalk.
- The bridge re-sends a yielding execute_luau about every 0.5 s: never yield in edit-mode snippets.
- Screenshots: execute_luau (edit) \`local c=workspace.CurrentCamera c.CameraType=Enum.CameraType.Scriptable c.FieldOfView=70 c.CFrame=CFrame.lookAt(Vector3.new(...),Vector3.new(...))\`, then call mcp__robloxstudio__capture_screenshot (load it with ToolSearch "select:mcp__robloxstudio__capture_screenshot,mcp__robloxstudio__execute_luau"); its result names the saved PNG ("source: <path>"): cp it. Afterwards set CameraType back to Enum.CameraType.Fixed. Views: lookAt((0,11,-63),(0,3,-22)) -> hub-after-1.png; lookAt((0,30,-125),(0,2,-35)) -> hub-after-2.png; lookAt((0,150,-120),(0,0,-30)) -> hub-after-3.png, all in ${HUBDIR}/shots/. Look at them (Read) and confirm the fixes show.
- If \`ioreg -n Root -d1 | grep CGSSessionScreenIsLocked\` prints Yes, the screen is locked: screenshots fail; note it and skip them.
Work test-first where a finding is checkable: strengthen or add the check, see it fail, fix, see it pass. Finish with mapcheck and the four playtests, then append lines to ${HUBDIR}/progress.md ("Final review: ..." with what was fixed and the test results; "Ruling: ..." for anything skipped, with the cost if wrong). Return the structured result.`

const planPrompt = hubDoc => `${CTX}
${NO_STUDIO}
Write the implementation plan for the worlds and the eggs from the reviewed designs: ${DESIGN}/shared.md, world1.md ... world5.md and eggs.md (each critiqued and revised). Also read the hub final review ${hubDoc || HUBDIR + '/final-review.md'} (anything left open there that belongs to shared work goes into Task 0).
Write:
1. docs/superpowers/specs/2026-10-30-worlds-plaza-design.md: the decided design for the worlds, walls and eggs, condensed from the design docs (per world: what is built, removed, palette, budget), ending with "Calls made without the owner".
2. docs/superpowers/plans/2026-10-30-worlds-plaza.md in exactly the format of docs/superpowers/plans/2026-10-29-hub-plaza.md (agentic-worker header, Goal, Architecture, Tech Stack, Spec, Global Constraints, Review Focus, then tasks with Files / Interfaces / checkbox steps: failing checks first, build, push + mapcheck + named playtests, gameplay fingerprint equal to the baseline, screenshots with the exact camera CFrames, ledger line). Tasks: Task 0 groundwork (rollout switch, gameplay pinning and fingerprint baseline, shared helpers moved up, shared Plaza builders, shared checks; worlds look unchanged after it), Tasks 1-5 = worlds 1-5 in play order (each flips its world to Plaza and ends with screenshots), Task 6 eggs, Task 7 cleanup (delete old world code and checks, full suite, final screenshots, budget report). Each task must be executable by one agent without guessing: exact names, sizes, colours, counts, positions, check names. Where a design doc is vague, decide and mark it "Ruling:".
3. The ledger .superpowers/sdd/2026-10-30-worlds-plaza/progress.md with a header like ${HUBDIR}/progress.md (plan, spec, executor: one workflow per area, owner rules: no commits, no creatures, screenshots after each area).
Return the structured summary.`

const completenessPrompt = `${CTX}
${NO_STUDIO}
Completeness check of docs/superpowers/plans/2026-10-30-worlds-plaza.md and docs/superpowers/specs/2026-10-30-worlds-plaza-design.md against: the original spec, the survey .superpowers/recon/worlds-2026-10-29.md (every builder, creature item, mapcheck line and crowding knob it lists must be handled or explicitly kept), the design docs in ${DESIGN}, and ${HUBDIR}/final-review.md. Find what is missing, contradictory, unbuildable or unverifiable: a task without a check that would catch its failure; a mapcheck line that will fail and is not replaced; a stream trap not handled; a world task that changes another world; egg sizes or hooks touched; a step that needs a guess. Return gaps with severity and where to fix them.`

const planFixPrompt = gaps => `${CTX}
${NO_STUDIO}
Fix these gaps in docs/superpowers/plans/2026-10-30-worlds-plaza.md (and docs/superpowers/specs/2026-10-30-worlds-plaza-design.md where needed). Edit in place and keep the format.
Gaps (JSON): ${JSON.stringify(gaps)}
Return the list of changes.`

// Hub: review (3 lenses) -> judge -> fix in Studio (the only Studio user in this workflow)
const hubBranch = async () => {
  const reviews = (await parallel(HUB_LENSES.map(l => () =>
    agent(hubReviewPrompt(l), { label: `hub-review:${l.key}`, phase: 'Hub review', schema: FINDINGS_SCHEMA })))).filter(Boolean)
  const findings = reviews.flatMap(r => r.findings || [])
  log(`hub review: ${findings.length} findings to verify`)
  const judged = await agent(judgePrompt(findings), { label: 'hub-judge', phase: 'Hub review', schema: JUDGE_SCHEMA })
  let fix = null
  if (judged && judged.confirmed.length) {
    log(`hub: ${judged.confirmed.length} confirmed, fixing in Studio`)
    fix = await agent(fixPrompt, { label: 'hub-fix (Studio)', phase: 'Hub review', schema: FIX_SCHEMA })
  }
  return { judged, fix }
}

// Worlds: shared framework (critiqued) -> per-world + eggs designs, each critiqued as soon as it lands
const designBranch = async () => {
  phase('Shared')
  const shared = await agent(sharedPrompt, { label: 'shared-design', phase: 'Shared', schema: SHARED_SCHEMA })
  if (!shared) throw new Error('shared design failed')
  await critiqueLoop(shared.doc_path, 'shared')
  const items = [...WORLDS, { k: 'eggs', key: 'eggs', name: 'Eggs' }]
  const designs = await pipeline(items,
    it => agent(it.k === 'eggs' ? eggsPrompt : worldPrompt(it), { label: `design:${it.key}`, phase: 'Worlds', schema: DESIGN_SCHEMA }),
    async (d, it) => {
      if (!d) return null
      await critiqueLoop(d.doc_path, it.key)
      return { key: it.key, name: it.name, doc: d.doc_path, parts: d.part_estimate, removed: d.removed, summary: d.summary }
    })
  return { shared, designs: designs.filter(Boolean) }
}

const [hub, design] = await parallel([hubBranch, designBranch])
if (!design) throw new Error('design branch failed')

phase('Plan')
const plan = await agent(planPrompt(hub && hub.judged ? hub.judged.doc_path : null), { label: 'planner', phase: 'Plan', schema: PLAN_SCHEMA })
let gapsLeft = []
for (let round = 1; round <= 2; round++) {
  const g = await agent(completenessPrompt, { label: `completeness:r${round}`, phase: 'Plan', schema: GAPS_SCHEMA })
  const gaps = (g && g.gaps) || []
  const serious = gaps.filter(x => x.severity !== 'minor')
  log(`plan round ${round}: ${serious.length} serious gaps, ${gaps.length - serious.length} minor`)
  gapsLeft = gaps
  if (!gaps.length) break
  await agent(planFixPrompt(round === 1 ? gaps : serious), { label: `plan-fix:r${round}`, phase: 'Plan', schema: REVISE_SCHEMA })
  if (!serious.length) { gapsLeft = []; break }
}

return {
  hub: hub ? { confirmed: hub.judged ? hub.judged.confirmed.length : 0, review: hub.judged && hub.judged.doc_path, fix: hub.fix } : null,
  shared: design.shared.summary,
  designs: design.designs.map(d => ({ key: d.key, parts: d.parts, removed: d.removed, summary: d.summary })),
  plan,
  gapsLeftAfterRound2: gapsLeft,
}