# Voxel brainrots: design

Date: 2026-10-21. Status: draft for owner approval.

## Intent

The owner saw a Reddit picture (r/robloxgamedev, "I found this brainrots model that I see in a lot") of a lineup of
brainrots in a chunky voxel style: bright saturated colours, big cartoon eyes, wide toothy grins, and glowing,
sparkling effects. They want all 21 brainrots in Dragon Roll Brainrots to look like that ("everything").

A throwaway test (Toastino Saltellino, Blender scene `VoxelSpike`, script kept as
`docs/superpowers/specs/2026-10-21-voxel-toast-spike.py`) settled the look. The owner first asked for "more
prominent features and less blocky", then approved the second version: "use this look".

## The approved look (reference: the spike's second version)

- **Voxel size:** half of the first try. In the spike that is 0.125 Blender units per voxel on a body about
  14 x 16 "units" (3.5 x 4 studs before rarity scaling), so a Common body is about 28 voxels wide. Curves read as
  smooth-ish staircases, not big steps.
- **Prominent features:**
  - big round eyes that stick out from the face, with large dark pupils and a white shine
  - thick eyebrows
  - a wide open grin with separate white teeth on black, and a tongue where it fits
  - cheeks that stand out from the face
  - arms ending in white glove hands
  - rounded shoes with white soles
  - the character's signature prop exaggerated (the toast got a big dripping butter pat)
- **Colour:** bright, saturated versions of each character's current colours. Each surface has a darker edge
  shade, like the toast's crust rim. The spike varied each voxel's brightness by ±5%; see "Colour in Studio".
- **Characters stay the same characters**: same idea, silhouette and proportions as today's models in
  `assets/blender/chars.py`. Only the style changes.

## Effects by rarity (owner's decision)

Sparkles and glow only from **Epic** up, growing with rarity. Mutations stack on top, whatever the rarity.

| Rarity | Glow and sparkles |
|---|---|
| Common, Uncommon, Rare | none |
| Epic, Legendary, Mythic | yes, bigger and brighter each tier |
| Secret | the full effect from the reference picture: dense sparkles, strong glow |

Today `Config.Rarities` gives Uncommon and Rare some glow and particles. Those drop to 0.

## Constraints

- **Pipeline (owner's decision): model in Blender, bring into Studio.** Use the existing route: `assets/blender/*.py`
  → `export.py` → `assets/brainrots.fbx` + `ModelPalette.lua` → File → Import 3D (osascript clicks; the Mac must be
  unlocked) → `build/models.luau` rigs the models. See the project memory and `kit.py` / `chars.py` headers.
- **Rig contract stays:**
  - region meshes named `<Model>__<Group>-<Region>`
  - groups Body / Head / WingL / WingR, with Head and wing pivots in `PIVOTS`
  - eye regions named `Eye…`, so mutation tints skip them
  - the size `ScaleTo` expects, about today's per-character size, so plots, egg displays and hatch reveals still fit
- **Mesh budget:** under 10k triangles per model. The spike toast is about 7.6k. Merge coplanar faces if a big
  character goes over.
- **Mutations must keep working:** `BrainrotVisuals` styles tint and recolour every non-eye part.
- **Nothing ships without the suite passing:** `tools/check.py` plus the playtest checks, especially
  modelstest, hatch, machine and egglook.

## Colour in Studio

Studio colours each region MeshPart from the palette with one flat colour, so per-voxel shading is lost. Builder's
call: give each main surface 2–3 shade regions (for example `Crust`, `Crust_2`), assigned per voxel, to keep the
speckled look within the existing palette pipeline. A texture bake is out of scope.

## Goals

1. All 21 brainrots rebuilt in the approved voxel style, recognisable as their current characters.
2. Rarity effects as in the table above.
3. In-game everywhere the old models were: plots, hatch reveal, egg/kiosk displays, mutation machine.

## Non-goals

- New characters, renamed characters, changed rarities or income.
- New animations. The existing idle and Head/wing joints are reused.
- Voxel eggs, props or world. Brainrots only.
- Publishing the place.

## Anti-goals (fail even if it works)

- Characters that no longer read as themselves: a toast that isn't obviously toast.
- Small faces. The face is the point: eyes and grin must be readable from the camera at plot distance.
- Common brainrots that sparkle.
- Broken mutations, rigs or plot fit after the swap.

## Left to the builder

- How to voxelize. The likely route: keep each look's shape list in `chars.py`, turn the primitives into
  inside-tests, sample them on the voxel grid per region, and replace `eyes` / `smile` / `arm` / `legs` with the
  bigger spike-style features. The spike's `ell` / `cap` sampling shows the idea.
- Exact particle rates, light ranges and Secret's effect, within the table above.
- Per-character signature-prop exaggeration.
- Builder's call (anti-goal: small or unreadable faces): mutation tints skip the whole face, meaning eyes, brows,
  mouth, teeth, tongue and cheeks, not only `Eye…`. Done by widening the `bodyParts` filter in
  `BrainrotVisuals`, so a Gold mutation doesn't turn the grin gold.
- Old smooth models are replaced in place: `chars.py` and `models.blend` are overwritten, and git keeps the old ones.
- Showing the owner a lineup render of all 21 in Blender before the Studio import, for a go/no-go.
