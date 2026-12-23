# Whole map in the Plaza style — design

## Intent
The owner asked to "redo the whole map using the plots but don't use the design but the way it was built": the same
hand-built detail and moving parts as the Garden Cottage plots, but every area keeps its own look. After seeing three
hub mockups (Base Camp, Fairground, Training Grounds) they said "make it more neutral and less crowded", then picked
the fourth, **Plaza**, as the direction. Then: "redo the whole map", area by area, built straight in Studio with
screenshots after each area, and "redo the eggs too".

So the whole map becomes calm, natural and uncrowded: fewer but well-made hand-built pieces, open ground, gentle
movement, each area in its own colours.

## Goals
- Hub rebuilt as the Plaza mockup (`docs/superpowers/specs/2026-10-29-hub-plaza-mockup.js`, published at https://claude.ai/artifact/9AsngFJ2ajuA2VJLmMd1eX).
- The five worlds (Grassy Base, Pine Forest, Frozen Cliffs, Volcano Ridge, Sky Peak) and their canyon walls redone in
  the same treatment, each keeping its own palette and feel (separate plan, after a survey of what each world has).
- The eggs redone (models, their spots and labels, and the rolling egg's look) in the same treatment.
- Screenshots to the owner after each area; tests stay green.

## Non-goals
- No gameplay changes: the path, gates, egg spots, egg sizes and rolling behaviour, obstacle positions and colliders,
  plots, prices, prompts and their ranges stay as they are.
- The plots are done (Garden Cottage) and are not touched.
- No new systems beyond what a look needs.

## Anti-goals (a failure even if it works)
- Crowded or loud: many small props, carnival/sports/camp theming, saturated colours everywhere.
- Anything standing where players walk or where eggs roll.
- Animals or creatures anywhere (owner's rule): no statues, figures, mascots, skulls or wings.
- Heavy part counts that hurt phones.

## Constraints (owner's standing preferences and the codebase)
- "Lively" means the world itself moves. Motion uses Life.client.lua: tag `Lively` with `Motion` (Sway, Swing, Bob,
  Spin, Hover, Drift, Turn, Fall), `Amp`, `Period`, `Phase`, optional `Pivot`; breathing light uses the `Glow` tag.
- Game hooks that must survive (scripts and checks rely on them): `ShopStand` on the counter with its "Open Shop"
  prompt; `MutationMachine` on the panel with its "Use Machine" prompt; `MachineCore` on the core; `MachineRing` on the
  two rings with a `BaseCF` attribute (Hud.client.lua spins them from it); `Treadmill` on each belt with `Tier` and
  `SpeedPerSecond`; one treadmill per tier in one evenly spaced row; one shop at the row's end; `workspace.SpawnLocation`.
- mapcheck forbids these part names anywhere under `workspace.Map`: Arch, ArchGlow, FinishPost, FinishGlow, FinishBar,
  Checker, FinishBanner, FlagPole, Flag, and names starting `Arch_`.
- Build through build/map.luau (edit-mode script, `tools/push.py build/map.luau`), the same `part`/`deco`/`lively`
  helpers the plots use; checks in build/mapcheck.luau (edit mode) and build/checks/*.luau (playtest).

## The hub (decided: the Plaza mockup; values from plaza.js)
Layout stays: treadmills x = −40…40 step 16 at z −25; shop counter 14 × 5 at (62, −25), used from −z; machine at
(−60, −50), panel 16 × 3 × 4 at z −58, used from −z; spawn 12 × 12 at (0, −50); canyon mouth at z −70.
- **Spawn plaza:** a round paved disc (kerb ring r 13, paving r 12.3, top ≈ 0.4) with a fine inlay of rings and rays
  and a softly glowing ring (r ≈ 11.85); the spawn pad keeps 12 × 12 as light stone on a darker plinth with a simple
  star inlay, its long point toward the path.
- **Walks** (light paving, top 0.25, darker kerbs): promenade x −50…73, z −38.6…−34.4; cross walk x −71…33.8,
  z −66.2…−61.8; step into the canyon x −4…4, z −71…−66.2; machine apron x −71…−49, z −61.8…−59.8; shop forecourt
  x 53…71, z −34.4…−27.6. Everything else stays grass.
- **Treadmills:** clean timber frames (base 8 × 0.8 × 14, light side rails, belt 6.1 wide with top at 1.35, a motor
  hood at the −z end), the console on two posts tilted −8°, a cream board with the tier colour stripe, labelled
  "<Name>  +N Speed/s" on both faces, timber cap, side hand rails. Belts stay plain (no rolling slats).
- **Pergola** over the row: posts on stone footings at x −48, −16, 16, 48 and z −33.5, −14.5 (only in the gaps), top
  10.5, knee braces, two main beams, rafters every 8 studs, top slats, one "TREADMILLS" board on the front beam, vines
  with nodding white blossoms on the four back posts.
- **Shop:** a small timber kiosk: deck, white-boarded counter (the 14 × 5 counter), posts, back wall, closed side toward
  the treadmills, half wall on the far side, red tiled roof (ridge 12.6) with white barge boards and gable ends; a
  SHOP / PLOTS & TREADMILLS board standing on the ridge and a second on the side wall facing the treadmills; an iron
  weathervane swinging gently on the ridge; a shelf of potted plants; two big pots with round shrubs at the forecourt.
- **Machine:** on a round stone dais (r 12, low enough to step onto), seven stone planters with nodding flowers on the
  north and side arcs (south open for the panel); the machine itself hand-built: stepped stone plinth (r 8), brass ring,
  glass case and dome on white ribs, stone crown with a brass finial, the core on a brass stem breathing, two rings
  turning. Panel: stone pedestal, timber panel block with "SPIN TO MUTATE", one softly glowing red button. Sign:
  MUTATION MACHINE / SPIN TO MUTATE on a board between two tall posts with a lintel, behind the machine, turned 45° to
  face the spawn.
- **Path gate:** two stone pillars at x ±31.4, z −64 (plinth, shaft, capital), a lantern on each, a timber lintel
  (y 15.7) with a board standing on it: THE PATH / ⬆ LEVELS 1–5 / WALK UP, ROLL DOWN toward the hub, WELCOME BACK /
  SHOP · TREADMILLS · MUTATION MACHINE toward the canyon; two green cloth banners with a leaf on the pillars, swinging.
- **Greenery and furniture:** eight trees in stone planters toward the side walls at (−92, −46), (−106, −26),
  (−124, −44), (−64, −20), (92, −48), (106, −27), (124, −45), (84, −20); four lamp posts along the promenade at z −40.6,
  x ±12, ±34; four benches; a few petals drifting (the hub's existing petals, thinner).
- **Moving:** trees, shrubs and flowers Sway; banners Swing; weathervane Swing about the vertical; lamps, lanterns,
  spawn ring, red button and core Glow; machine rings spin (Hud); petals Fall.
- Budget about 500–700 parts. Signs are SurfaceGui text: cream boards, walnut letters, a short red dash.

## Walk zones (checked for every hub part; flat paving under the lower bound is fine)
Spawn pad x −7…7, z −57…−43, y 1.2…12 · spawn to the path x −30…30, z −70…−43, y 1.2…14 · canyon mouth x −100…100,
z −140…−67, y 0.6…30 above the slope · plot-front lane x −140…140, z −11…0, y 0.6…14 · shop counter front x 52…72,
z −36…−28, y 0.6…9 · machine panel front x −68…−52, z −68…−60.5, y 0.6…10 · each treadmill x ±3.2 around it,
z −29.5…−12, y 1.6…7.5.

## The worlds and the eggs (principles; specifics come with their plan)
Per world: keep its palette and signature (grass and flowers; pines and timber; snow and ice; dark rock and lava;
white stone and gold), thin the dressing to fewer, better pieces, calm the colours, rebuild signs and gates in the
Plaza manner, and remove creature décor (dragon skulls, golden wings, snowmen). Eggs: calm, hand-built egg spots and
labels per world; egg models and the rolling egg restyled without changing sizes or rolling.

## Left to the builder
Exact part breakdown and names (within the rules above), materials, how motions map onto parts, check implementation,
and the order of work inside each task.

## Calls made without the owner (theirs to overrule)
- The Blender shop, machine and treadmill models give way to hand-built parts (as the plots did).
- Belts stay plain (no rolling slats).
- No commits until the owner says so; a patch backup of the garden-plots work is in `.superpowers/backup-2026-10-29-garden-plots/`.
