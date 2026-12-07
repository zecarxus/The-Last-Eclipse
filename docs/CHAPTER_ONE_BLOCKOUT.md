# Chapter One — Forest Region Blockout Plan

**Status:** Partially implemented blockout — authored trail ribbons, vegetation clearance, subtle terrain height field and static terrain collision are in source; final terrain shaping and path conformity remain pending.  
**Parent geography:** `docs/WORLD_ATLAS.md` (regional Atlas A).  
**Source reference:** Current procedural layout in `scripts/main.gd` on main, audited 2026-12-05.  
**Coordinate convention:** Local Godot X/Z plane; +X east, -X west, -Z north, +Z south. Y is elevation.  
**Current prototype footprint:** 136 × 136 units, centred on (0, 0), approximately X/Z -68…+68. The northern-approach terrain begins beyond the forest's southern edge.

> **Preservation rule:** Keep the existing story beats and the current source coordinates as the starting reference. This document organizes them into routes and readable spaces; it does not declare the current prototype geometry final. Any future coordinate changes should be recorded here and in the source audit in `WORLD_ATLAS.md`.

## 1. Design goals

The forest is the first substantial exploration region, not a maze of objective markers. It must:
- make the six scattered landings feel like a real separation across one continuous woodland;
- let the group find and reunite at a sheltered camp;
- give players a readable mental map using the watchtower, old road, streams and terrain;
- allow exploration in more than one order while keeping the clue progression understandable;
- make the caravan feel connected to an old trade route;
- make the monument/chamber feel older and deliberately set apart;
- lead naturally south from the forest into the northern approach and Edrath's northern gate;
- remain comfortable to navigate as a six-player group on a phone.

The atmosphere is cold, moonlit and quietly uncanny, but the camp and some forest pockets should feel safe and restorative. Avoid a uniformly threatening forest.

## 2. Existing source anchors (do not confuse with final terrain)

| Feature | Current local position (X, Y, Z) | Source role |
|---|---:|---|
| Player's initial landing/spawn | (0, 1, +5) | South side of camp clearing |
| Reunion camp | (0, 0, +0.6) | Group rest and navigation hub |
| Broken Survey Marker | (+4, 0, -5) | First inspectable clue |
| Old Watchtower | (0, 0, -12) | Landmark and gated map case |
| Sealed Stairwell | (+4.5, 0, -16) | Access interaction to chamber |
| Unfamiliar Footprints | (-7, 0, -15) | Second inspectable clue |
| Caravan wreck | (-5.5, 0, -28) | Later-unlocked ledger clue |
| Crew search 1 | (-13, 0, -4) | West/northwest search |
| Crew search 2 | (+14, 0, -9) | East/northeast search |
| Crew search 3 | (-18, 0, -20) | Outer west search |
| Crew search 4 | (+16, 0, -27) | Outer east search |
| Crew search 5 | (+1, 0, -35) | Far north search |

The original 90 × 90 terrain blockout has been expanded to 136 × 136 units with a 64 × 64 terrain grid and subtle layered elevation. The original 42-tree inner story area remains; an additional 164-tree outer woodland uses batched trunk/canopy visuals, individual trunk collision, and batched moss, fern-like ground cover and rocks. The western stream remains a visual blockout, not a navigable water simulation. See `docs/FOREST_EXPANSION_IMPLEMENTATION.md`.

## 3. Top-down spatial reading

The diagram combines existing anchors with proposed route corridors. Route lines and terrain zones are design intent, not current implemented paths. Not to scale.

```text
                              NORTH (-Z)
                                  ^
       WEST (-X)                  |                  EAST (+X)

   [Crew 3]                   [Crew 5]                [Crew 4]
   (-18,-20)                    (1,-35)               (16,-27)
       \                         |                       /
        \       OLD ROAD / NORTH FOREST SPINE          /
         \       Caravan wreck (-5.5,-28)              /
          \              [CARAVAN]                    /
           \                 |                       /
            \       Watchtower ridge                /
             \        [WATCHTOWER] (0,-12)          /
              \          /       \                 /
     Footprints (-7,-15) /         \ Stairwell     /
          [CLUE 2] -----/           \ (+4.5,-16) /
                  \                   \          /
                   \                   [CHAMBER*]
                    \                             
       [Crew 1]      \        CAMP CLEARING       [Crew 2]
       (-13,-4)       \       [REUNION CAMP]       (14,-9)
                       \         (0,0.6)          /
                        \           |            /
                         \    Survey Marker    /
                          \      (+4,-5)       /
                           \        |
                              SPAWN
                              (0,+5)

                                  v
                              SOUTH (+Z)
                     TO THE FOREST'S SOUTHERN EXIT
                         / NORTHERN APPROACH
                         / EDRATH'S NORTH GATE

*The chamber is currently a separate underground coordinate reached by teleport,
not a physically traversable stairwell. The diagram shows narrative adjacency only.
```

### Route hierarchy

- **Primary orientation spine:** the old northbound trail linking the camp's northern side, watchtower area and caravan road. It gives the forest a direction players can remember.
- **Clue loop:** a short branch from camp toward the survey marker, then west/northwest toward the footprints and watchtower. Players can inspect the two traces in either order.
- **Watchtower spur:** the map case becomes interactable after both traces have been inspected. The stairwell remains a nearby but initially sealed discovery.
- **Caravan branch:** the wreck sits farther north on or beside the old trade route. It is only made relevant after the chamber return, as in the existing objective sequence.
- **Crew-search loops:** each separated crew marker should be reachable from a nearby trail or clearing and have a legible way back toward camp. Avoid placing a marker deep inside impassable tree clusters.

## 4. Spatial zones

These are blockout zones, not new named locations or story canon.

### Zone A — Reunion bowl (around camp and spawn)

**Anchor:** camp (0, 0.6), spawn (0, +5).  
**Purpose:** Safe-feeling orientation space and first social pause.

- Keep a clear central radius around the camp for six players, companions, bedrolls, shared supplies and the fire.
- Leave a readable path from spawn into the camp without threading between props.
- Let tree trunks frame the clearing rather than enclose it like a fence.
- Provide at least two visible exits: one toward the east/survey marker and one toward the northern/western forest.
- Use warmer firelight and a slightly calmer ambience here; it should feel like a place the group has reclaimed.

### Zone B — Eastern survey spur

**Anchor:** Broken Survey Marker (+4, -5); crew search 2 (+14, -9).  
**Purpose:** First clue and a short exploration loop.

- Preserve an open pocket around the marker so its silhouette is visible at phone scale.
- Let the marker sit beside a faint old survey line or stone edging, not on a bright artificial beacon.
- Connect the spur back to camp and onward to the northern route.
- Crew search 2 should feel like a small detour, not a dead-end that requires retracing a long distance.

### Zone C — Western trace hollow

**Anchor:** footprints (-7, -15); crew search 1 (-13, -4); crew search 3 (-18, -20).  
**Purpose:** Second clue and a quieter, less maintained part of the forest.

- Make the footprint clue readable from a short approach; use ground material/pressed vegetation rather than a tiny glowing decal.
- Use a shallow low point, damp soil or a narrow stream edge to explain why tracks remain visible.
- Keep a return path toward the camp/watchtower loop.
- The two western crew searches should occupy distinct clearings so finding one does not automatically reveal the other.

### Zone D — Watchtower ridge

**Anchor:** watchtower (0, -12); stairwell (+4.5, -16).  
**Purpose:** Strong vertical landmark and first gated progression point.

- The watchtower should rise above the canopy enough to be seen from at least one camp-side opening and one northern approach.
- Its base should have a modest open apron for a six-person group to gather.
- The map case must be visually distinct from ordinary decoration and accessible after the two clues.
- Keep the stairwell nearby but not visually swallowed by the tower. The player should understand they are separate objects.
- The terrain can rise gently toward the tower, creating a natural ridge without a difficult climb or narrow choke point.

### Zone E — Northern old-road corridor

**Anchor:** caravan wreck (-5.5, -28); crew search 5 (+1, -35); crew search 4 (+16, -27).  
**Purpose:** Connect the forest's clue spaces to the later caravan discovery and the wider northern approach.

- The old road should be more legible than surrounding animal trails, but broken and overgrown.
- The caravan belongs on the road edge or a small pull-off, not in the centre of a dense grove.
- Keep a sightline or sequence of smaller landmarks that helps players orient north.
- Crew search 4 and 5 should be offshoots from the corridor, not placed directly on the road.
- The north boundary should suggest the forest continues beyond the playable slice; do not make the edge look like an invisible wall.

### Zone F — Southern forest exit (future blockout)

**Anchor:** south side of the current footprint, beyond the camp/spawn side.  
**Purpose:** A gradual transition from wilderness toward the northern approach and Edrath.

- The current prototype does not yet contain a designed road-to-gate region.
- Do not simply place the northern gate at the south edge of the forest patch.
- Build a distinct northern-approach region with a maintained road, roadside life, patrol/checkpoint and a view of Edrath's gate.
- Connect the forest's old road to the approach through a natural threshold: a ridge gap, stream crossing or change in road construction.
- Preserve the guards' unease about this route without deciding yet whether the road is officially closed, forgotten or merely unused.

## 5. Sightline and landmark rules

- The watchtower is the primary vertical landmark. Its silhouette should be recognizable against the sky, not hidden by the nearest canopy.
- The campfire is a local comfort point, not a visible beacon from every part of the forest.
- The survey marker and footprints should be discoverable through environmental composition and path logic, not floating question marks everywhere.
- The caravan should be found by following the old road or noticing its broken silhouette; do not reveal the ledger from across the map.
- The monument/chamber is reached through the clue chain and should not be explained by a giant visible icon.
- Use a few open canopy windows to frame the moon, tower and distant ridge.
- Watercourses should follow the slope and reinforce north/south orientation; exact stream positions remain to be authored.
- The forest boundary should use terrain, dense vegetation and distant silhouettes rather than a visible square edge.

## 6. Elevation and terrain plan

The current prototype is essentially flat. The blockout should introduce gentle, readable elevation rather than platforming complexity.

| Area | Suggested terrain character | Gameplay purpose |
|---|---|---|
| Reunion bowl | Broad, gently sheltered hollow | Safe gathering and clear movement |
| Eastern survey spur | Slightly raised, dry shoulder | Readable clue placement |
| Western trace hollow | Shallow damp depression | Track visibility and quieter mood |
| Watchtower ridge | Highest local rise | Landmark and long sightline |
| Northern old road | Uneven but walkable descent/contour | Route readability |
| Southern exit | Gradually opens and levels | Transition toward settled land |

No numeric heights are locked. Establish the height profile in the editor before placing final paths and tree roots. Avoid steep slopes that cause camera clipping or make six-player movement awkward.


## 8. First authored trail pass — 2026-12-06

The source now builds a deterministic route network over the prototype ground:
- Main northbound old-road spine from the camp side past the watchtower ridge toward the caravan and north boundary.
- Eastern survey / crew-search spur.
- Western footprints and outer crew-search spur.
- Northern/eastern caravan-side crew-search spur.
- A short western camp-side search spur.



A separate southbound trail now leaves the camp-side clearing and runs toward the forest's southern boundary. It is deliberately distinct from the northbound watchtower/caravan spine: the northern route supports exploration and the caravan clue, while the southern route establishes the eventual exit toward the northern approach to Edrath. The trail is a provisional corridor, not a finished region transition.

Trail ribbons are low-profile visual blockout strips. Each authored route span is subdivided into pieces no longer than approximately 1.5 world units, with each piece sampling the shared terrain height function. Tree placement rejects the trail corridors and keeps a buffer around existing story anchors; the inner story-area scatter places up to 42 trees; the outer woodland extension adds 164 batched trees beyond the original footprint.

**Still not implemented:** final sculpted terrain, stream physics, path-edge dressing, final path collision, authored landing clearings and final Blender environment art. The generated terrain now has static triangle collision and gentle elevation. The trail ribbons remain visual-only route-readability geometry.


## 9. Terrain and western stream pass — 2026-12-06

The flat ground plane was replaced by a generated 90 × 90 terrain mesh with static triangle collision, then expanded on 2026-12-07 to 136 × 136 units with a 64 × 64 grid and a second low-amplitude elevation layer. The first height field is deliberately subtle: a broad low ridge supports the watchtower area, a shallow bowl keeps the reunion camp readable, and a western drainage hollow provides a natural route for a narrow tributary.

A low-profile visual stream ribbon follows the western hollow. Existing trails, tree trunks, ground accents, the camp, crew-search markers, clue anchors, watchtower, stairwell, caravan and player spawn now sample the same height function so they sit on the shaped ground rather than remaining at the old flat Y level.

**Limitations:** the stream is visual-only (no water physics or crossing gameplay); terrain resolution is a first-pass grid; trail ribbons now follow the height field in short pieces but remain visual-only and have no path collision; there is no sculpted bank detail, bridge or terrain LOD. Automated Godot import/startup validation and mobile performance testing are still required.

## 10. Navigation and group movement acceptance

Before adding final art, the blockout should pass these tests:

1. From the camp, a player can identify at least two plausible routes without a HUD arrow.
2. The watchtower can be used as a navigation landmark from more than one clearing.
3. Both clues can be found in either order.
4. All five crew markers are reachable without crossing a forced single-file choke point.
5. A group of six can gather around the camp, tower and caravan without everyone overlapping.
6. Players can follow the old road from the tower area toward the caravan without needing a waypoint.
7. The caravan reads as a trade-route wreck.
8. The monument/chamber route feels older and more secluded than the merchant road.
9. Important objects remain readable on a small landscape phone screen.
10. No path is obscured by random tree placement or non-colliding decorative clutter.
11. The forest edge communicates a continuation toward the northern approach rather than a hard map boundary.
12. The route remains comfortable with the third-person camera and touch controls.

Do not assign travel-time targets until the player movement speed and camera are manually tested on the target device.

## 8. Chamber transition — decision and recommendation

**Current source behaviour:** inspecting the stairwell teleports the player to a separate underground chamber at approximately (0, -6, -45). Inspecting the exit teleports the player back near the watchtower. There is no traversable staircase connecting the surface and chamber.

**Recommended first playable implementation:** retain the surface stairwell as the narrative entrance, then use a short, controlled transition into a separately authored chamber scene/instance. Make the threshold visible and understandable (descending steps, darkness, a door/shaft and a short fade), but do not build a large vertical cave excavation solely to connect two small spaces. This is a production recommendation, not owner-approved canon.

Acceptance:
- the player sees a clear entrance and exit;
- the six-player group transitions together once shared progression is implemented;
- return places the party at the stairwell entrance, not an arbitrary point;
- the chamber is loaded/unloaded deliberately for mobile memory;
- the monument, six impressions and prophecy remain as established story elements.

## 9. Blockout implementation order

1. Freeze the current anchor list as a reference snapshot; do not move source objects casually.
2. Replace unconstrained random tree placement with deterministic tree clusters and explicit exclusion corridors around camp, clues, paths, crew markers and landmarks.
3. Establish the primary trail and two clue-search loops using simple ground strips or terrain shaping.
4. Shape the camp bowl, western hollow, watchtower ridge and northern old-road corridor.
5. Add only enough streams/rocks/vegetation to communicate slope and region identity.
6. Add the southern exit threshold and a separate northern-approach blockout.
7. Test navigation and group gathering in editor; then revise distances based on actual movement and camera behaviour.
8. Only after the blockout reads clearly, replace primitive landmarks and vegetation with authored assets.

**Do not begin with dense foliage, detailed props or final lighting.** The map must work in greybox form first.

## 10. Open decisions

- Exact location and design of the forest's monument path relative to the watchtower; current source only fixes the chamber and stairwell, not a separate surface monument.
- Whether the chamber is a separately loaded interior or a physically traversable underground scene. Recommendation above is provisional.
- Exact stream locations and ridge heights.
- Whether the uncharted village is physically reachable in Chapter One or only a ledger lead.
- The northern approach's first hamlet/checkpoint placement.
- Final forest footprint and travel durations after manual movement testing.

The Presence, extra footprints, distant silhouette, missing village and flying lighthouse fate remain unresolved. The blockout should create places where these questions can be explored, not answer them.


## 11. Terrain-following trail refinement — 2026-12-06

The trail ribbons are now split into short pieces (maximum target span approximately 1.5 world units). Each piece samples the shared terrain height function at its midpoint, reducing the floating/clipping that long single strips could show across the watchtower ridge and shallow hollows. The original authored route spans remain intact for tree and prop clearance checks.

This is still a visual blockout: no dedicated trail collision, edge dressing or manual in-editor visual inspection has been completed.


## 12. Western stream shoulder pass — 2026-12-06

The single broad underlay beneath the water ribbon has been replaced with two narrower raised shoulder strips, one on either side of the stream. Each shoulder samples the shared terrain height function at its own offset position, keeping the water channel visually distinct from its banks as the stream bends.

This is still a low-cost greybox treatment: no water simulation, wading, crossing interaction, bridge, shoreline collision or detailed erosion dressing is implemented.


## 13. Southbound forest-exit corridor — 2026-12-06

Added a separate route from the camp-side clearing toward the southern edge of the forest. This reconciles the local blockout with the world atlas: the northbound trail still serves the watchtower and caravan exploration loop, while the southbound corridor points toward the northern approach and Edrath's northern gate.

The forest's southbound route now extends to local Z +65. The forest terrain ends at Z +68, and the embedded northern-approach terrain begins at world Z +69; the approach roadhead begins at Z +65 and crosses the seam. The continuous connection remains greybox and still requires in-editor/device navigation review.


## 14. Northern approach region preview — 2026-12-06

A separate preview scene now provides the first spatial greybox for the region beyond the forest:
- A gently rolling terrain field with collision, bounded to a distinct region beyond the forest's expanded 136 × 136 patch.
- A southbound road that begins as a rough old track and reads as more maintained toward Edrath.
- Three provisional roadside buildings to suggest farms/hamlets and ordinary life.
- A patrol shelter/checkpoint placed beside the road, not as an impassable barrier.
- A distant, deliberately simple north-gate silhouette to give the road a destination and establish a long sightline.

**Files:** `scenes/northern_approach_preview.tscn`, `scripts/northern_approach_preview.gd`.

**Not yet implemented:** transition from the forest, party-preserving spawn/arrival, NPCs, patrol routines, interiors, interactables, final settlement placement, final gate architecture, or visual/manual navigation review. This is a separate greybox preview and must not be described as a connected playable region yet.


## 10. Northern approach checkpoint — current implementation

The patrol shelter is now an inspectable landmark using the same `interactable.gd` script and A-button / nearby prompt flow as forest clues. Its noticeboard establishes that the maintained road is regulated by the Crown, the old western track is officially closed, and travellers should remain on the marked route after dusk. A small handwritten warning introduces unease without forcing the player down a specific route.

The interaction is source-wired because the northern region is instantiated before the player is created and the player caches the shared `interactables` group on startup. It is not yet visually reviewed in Godot or on Android. The shelter geometry and noticeboard remain greybox art; do not treat this as a finished checkpoint, NPC scene or gate interaction.


## 11. Northern approach wayfinding — signpost

A physical timber signpost now stands beside the roadhead, pointing toward Edrath and the old western track. The old-track direction has a crossed-out warning in its inspect text, while a fresh instruction repeats: keep to the lanterns. It is registered with the same shared interactable system as the patrol noticeboard and forest clues.

The sign is a low-cost greybox landmark with 3D labels, not final art. Its source and validator checks are committed, but its readability, orientation in the live camera, and interaction range have not yet been manually reviewed in Godot or on Android.


## 12. Edrath — first inhabited street blockout

The approach terrain and road now continue beyond the northern gate. The gate's former full-width wall is split into two wings, leaving a central passage aligned with the road. Beyond it is a small first street containing an inn, workshop, storehouse and market stall. Three static citizen silhouettes can be inspected: a gate guard, a market seller and a workshop hand. Their descriptions establish ordinary civic activity and current road concerns.

This is a deliberately small greybox, not the full Edrath city. The citizen placeholders are not animated, the buildings are not enterable, and most building geometry has no collision. The gate opening, street layout, terrain seam and interaction distances still require runtime inspection. No Android build/device test has occurred.


## 15. Optional historical echoes — design proposal

The forest may contain rare moments where another time briefly overlaps the present. The first candidate is an optional alternate-history encounter involving Marcus Junius Brutus. A single crew member can discover it; nearby companions may join, but the whole party is never forced into the scene. The player may intervene, observe, or walk away. Any rescue is clearly fictional and does not rewrite the campaign's historical timeline.

See `docs/HISTORICAL_ECHOES.md` for historical framing, party rules, tone, audio direction and implementation order. This is currently narrative design only; no quest code or voice assets are implemented.
