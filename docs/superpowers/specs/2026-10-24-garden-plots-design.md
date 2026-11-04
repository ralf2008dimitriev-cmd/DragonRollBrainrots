# Garden Cottage plots — design

Date: 2026-10-24. Owner picked the "Garden Cottage" look from the 3D mockups
(https://claude.ai/artifact/8Ci7CpRPtkQRAr4zTCzpnw, Garden Cottage, version 2) and asked for two changes to it:
a path down the middle between the brainrots, and every brainrot turned to face that path.

## Why

The owner finds everything about the plots dull: flat pastel slabs, a small dark name board on a post, a plain green
UPGRADE board, white rings for spots, solid wedge ramps. Nothing on a plot moves except the brainrots. The rest of
the map was redesigned to be themed and "lively" (the world itself moves); the plots should match it.

## Goals

1. All six plots get the Garden Cottage look from the mockup (each keeps its own pastel floor colour).
2. A stone path runs from the entrance arch straight down the middle of the plot, between the two rows of spots.
   Upper floors get a rug runner down the middle of the deck.
3. Every brainrot on a plot faces the middle path: the left row turns to face right, the right row to face left.
4. Signs: the owner's name and total income per second on a board hanging from a wooden arch over the entrance; the
   upgrade sign/prompt becomes a striped market stall in front of the plot with a bobbing gold arrow.
5. Lively, using the existing Life system (tags `Lively` / `Glow`, `Util.Motion` kinds Sway, Swing, Spin, Turn, Fall):
   swinging name board, turning pinwheel on the arch, flickering lanterns and path lights, twinkling string lights on
   the deck railings, swaying flowers/bushes/trees, falling petals over the plots.
6. Coins pop off each brainrot: a small "+$<income>" rises and fades above it every couple of seconds (client only).

## Non-goals and anti-goals

- No animals or creatures (owner rule for the whole map).
- No gameplay changes: same 10 spots per floor and 3 floors, same prices, same spawn pad position, same floor-2/3
  landings and deck heights, same ProximityPrompts (upgrade, and whatever else is on a plot today).
- Not acceptable: anything that blocks walking onto the plot, onto the ramps, or up to floor 3 (build/checks/plotwalk.luau
  must still pass); signs that can't be read from the hub path; a big frame-rate drop on phones.

## Layout (studs, plot-local: plot centre x = 0, front edge z = 0, back edge z = 35, floor top y = 1)

Matches the mockup's Garden Cottage exactly; numbers below are the ones the mockup uses.

- Spot columns move from x = ±4.5 to x = ±5.5 (rows unchanged: z = 5.5 + row × 6.4). This makes room for the path.
  Spot discs keep their size (5.6 across). Upper floors use the same x/z.
- Path: stone, 3.6 wide, raised to y ≈ 1.4, z from 0 to 35, with a light stone curb on each side (x = ±1.97) and a
  step down to the ground in front (z ≈ −1.2). Four pairs of small lamp posts between the rows at x = ±2.4,
  z = 8.7 / 15.1 / 21.5 / 27.9 (glowing tops).
- Decks (floors 2 and 3): wooden planks, pink rug runner 3.6 wide down the middle; wooden railings (posts every
  ~2.6 studs, two rails) instead of white bars; string-light bulbs along the front and back railings.
- Ramps: the solid wedges become sloped wooden walkways (same 14 up / 21 along, same positions) on stilts with a
  hand-rail each side. Landings unchanged.
- Fence: white picket fence just outside the floor on the left, right and back, and on the front either side of the
  entrance gap (x −6.4 … 6.4). Corner lantern posts just outside the four corners.
- Entrance arch at the front edge (posts at x = ±5.8, ~10 tall, red two-tier roof cap, pinwheel on top). The name
  board (≈ 8.8 × 3.4) hangs from the arch on two ropes and swings. Text: "<DisplayName>'s Base" and "$<income>/s"
  (sum of `Util.Income` over the owner's brainrots, formatted with `Util.Money`), "Empty Base" when unowned.
- Upgrade stall in front of the plot at x ≈ +11, z ≈ −4.6: counter, four posts, red/white striped awning, green board
  "FLOOR 2" / "$500K" (then "FLOOR 3" / "$30M", then "MAX FLOORS"), gold arrow above it. The existing upgrade
  ProximityPrompt moves to the stall.
- Spots: stone pedestals; the existing rarity-colour SlotRing stays. Spots of unbought floors stay hidden.
- Garden dressing outside the fence: a flower box left of the entrance, bushes along both sides, a tree in each back
  corner. Exact spots are the builder's call as long as nothing overlaps the neighbouring plot's dressing or other
  hub geometry.

## How it's built (decided)

- Geometry goes in build/map.luau's PLOTS section (parts, like the rest of the map); `Plots.lua` keeps finding
  `plot.Sign`, `plot.UpgradeSign`, `plot.Slots`, `plot.Floors`, `plot.Spawn` by the same names, so data/placement
  code keeps working.
- Motion and glow use the existing Life tags and attributes (no new animation system).
- Brainrot facing is set where `Plots.Refresh` pivots each brainrot onto its slot.
- Checks: extend build/mapcheck.luau for the new plot geometry, add a playtest check that brainrots face the path,
  and keep plotwalk / plotfloors / floors / smoke passing.

## Left to the builder

Materials and exact colours (stay close to the mockup), part counts and how to keep them cheap, how the coin pops are
drawn and how often, which plot colours tint the rug or sign trim, the petal fall (the hub may already have it), and
the exact placement of dressing outside the fence.
