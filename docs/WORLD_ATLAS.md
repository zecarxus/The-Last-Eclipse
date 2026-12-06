# The Last Eclipse — World Atlas and Regional Layout

**Status:** Spatial planning draft — useful enough to guide blockouts, but not locked story canon.  
**Owner direction:** Establish the connected world geography before expanding multiplayer or building disconnected locations.  
**Orientation:** North is at the top of the schematic maps.  
**Scale:** Relative and functional, not kilometres. Travel bands are production estimates, not final in-world measurements.

> **Canon boundary:** This document proposes a coherent spatial arrangement so the team can build consistently. The neighbouring kingdom's name, exact borders, Edrath's capital name, exact distances, river names and the reason for the lighthouse emergency remain undecided. The owner's forest opening and established clues must be preserved. No map placement explains the Presence or resolves the forest mysteries.

## 1. World layout at a glance

The first campaign corridor is arranged so the six travel from their neighbouring kingdom toward Edrath, are forced down into a forest north of Edrath, then approach the kingdom's **northern gate from the north**. This preserves the existing northern-gates story beat without requiring the group to cross the entire kingdom.

### Regional schematic (not to scale)

```text
                                  N
                                  ^
             WEST                |                 EAST
   +-----------------------------+------------------------------+
   |                             |                              |
   |       HIGH NORTH RIDGE      |     EASTERN UPLANDS           |
   |       / old passes          |     / headwaters               |
   |                             |              ~~~               |
   |  NEIGHBOURING                |          OUTER WOODLANDS       |
   |  KINGDOM                     |              |                 |
   |  [departure city]            |      FOREST LANDING REGION     |
   |       |                      |      - six landing areas       |
   |  western road /              |      - reunion camp            |
   |  trade pass                  |      - old watchtower           |
   |       |                      |      - caravan road             |
   |       +---- FLIGHT ROUTE ----+-----> monument / old road       |
   |                             |              |                 |
   |                             |       NORTHERN APPROACH         |
   |                             |       hamlets / patrol road     |
   |                             |              |                 |
   |                             |        EDRATH — NORTH GATE      |
   |                             |              |                 |
   |                             |        CAPITAL / RIVER          |
   |                             |       market and civic core     |
   |                             |              ~~~~~              |
   |                             |        southern farmland        |
   +-----------------------------+------------------------------+
                                  v
                                  S
```

The schematic communicates adjacency, not exact coordinates. The flight route is a broad corridor, not a surveyed straight line. The forest is north of Edrath's northern gate; the group moves generally south/southeast from the landing area to reach it.

## 2. Spatial anchors and relative coordinates

For blockout planning, use a temporary world-atlas coordinate plane:
- **X:** west to east (west is negative, east is positive).
- **Y:** south to north (south is negative, north is positive).
- Origin `(0, 0)`: provisional centre of Edrath's capital.
- These are normalized planning units only. They are not Godot metres and must not be used as final gameplay distances.

| Anchor | Provisional position | Relationship / purpose |
|---|---:|---|
| Edrath capital centre | (0, 0) | Main social hub and river-valley centre |
| Northern gate | (0, +2) | Capital's north-facing entrance |
| Northern approach | (0, +4) | Road, patrol points and small roadside settlement |
| Forest southern edge | (-1, +7) | Old road descends toward the northern gate |
| Forest reunion/camp area | (-3, +9) | Sheltered central clearing; not the exact crash point |
| Watchtower ridge | (-5, +11) | Elevated landmark overlooking old road |
| Caravan road / wreck | (-1, +10) | A branch of the older route, accessible from forest |
| Monument / underground chamber | (-4, +13) | Older site reached from forest clues |
| Uncharted village marker | (-7, +14) | Map notation only; actual village location remains uncertain |
| Eastern uplands | (+8, +10) | Hills and headwaters; future expansion |
| Southern farmland | (+2, -7) | Food supply and market-road connection |
| Neighbouring kingdom frontier | (-18, +3) | Broad western/southwestern direction; border unresolved |
| Neighbouring kingdom departure city | (-23, +1) | Flying-lighthouse departure region; provisional |

**Coordinate caveat:** These anchors establish relative relationships only. Keep the map's broad shape and route logic consistent, but adjust the numeric positions when a scale study or playable blockout requires it. The coordinates do not establish national borders.

## 3. Major landforms and water logic (provisional)

A coherent first-pass geography needs a few strong natural structures that explain roads, settlement and travel.

### The Northwall ridge
A broken highland chain lies west and northwest of the forest corridor. It creates a natural land barrier between the neighbouring kingdom and Edrath's northern interior. Several old passes connect the two sides; only one is suitable for a regular merchant road. The ridge also gives the flying lighthouse a visible landmark during the journey.

This is a planning feature, not a confirmed border. The exact border may follow the ridge, a river or an old treaty line.

### The eastern uplands
Higher ground east/northeast of the forest provides the first plausible headwaters for Edrath's river system. It can support old quarries, small settlements, remote observatories and later chapter routes. Do not populate it all in Chapter One.

### The river valley
A substantial river system supports Edrath's capital and its trade. For the current layout, the river descends from the eastern uplands, skirts the eastern side of the capital and bends west/southwest through the wider realm. Smaller streams drain the forest toward the valley.

The exact channel, tributaries, floodplain and whether the river eventually reaches a coast or inland lake remain undecided. The capital's Riverside district should be placed where the river is navigable or can be made navigable through engineered works.

### Forest drainage
Use streams, wet hollows and small falls to make the forest feel like a real watershed. Water should help players orient themselves, but do not make every stream a compulsory route. A stream can be a calm landmark and a natural soundscape anchor.

## 4. Region definitions and connections

### Region A — Neighbouring kingdom (name undecided)

**Map position:** West/southwest of Edrath, beyond the broken highland corridor.  
**Role:** Home-side origin of the six's mission and the flying lighthouse.  
**Character:** Capable craftspeople, military/mercenary institutions, active trade and partial access to Edrathian engineering.

Connections:
- A land trade road through one established highland pass.
- A broader air route toward Edrath, used by the copied flying-lighthouse system.
- Diplomatic and commercial links that explain how Edrathian mechanisms or fragments became available.

Production scope: establish only enough geography to make departure, politics and trade understandable. The departure city need not be playable in the first forest milestone.

### Region B — Flight corridor

**Map position:** Broadly west-to-east/northeast from the departure region toward Edrath.  
**Role:** Opening flight sequence and the route the flying lighthouse attempts to complete.

The flight path should be a navigational corridor with visible landmarks rather than a perfectly straight line. The Northwall ridge and changing cloud layers can give the pilot a sense of direction. The vessel covers most of the journey before the emergency.

Do not place a precise crash pin on the world map yet. The six land separately across a forest area, and the final reason for the emergency remains unresolved. The fuel shortage is a known constraint in the flight design; it does not explain every strange event.

### Region C — Forest landing region

**Map position:** North/northwest of Edrath's northern gate, between the Northwall foothills and the eastern drainage country.  
**Role:** Chapter One's first playable wilderness.

Required authored subareas:
1. **Scattered landing clearings:** Five other crew members are found through exploration; the player's own starting landing is the sixth.
2. **Reunion clearing:** Sheltered camp location where all six can regroup, unpack the shared camp kit and barbecue. It should feel safe enough for a meaningful pause.
3. **Old watchtower ridge:** A visible vertical landmark, with an old map case and view over the forest road.
4. **Merchant road and wreck:** The destroyed caravan sits on or beside an older trade route, not randomly in the deepest wilderness.
5. **Monument path:** A quieter branch leads to the monument with the symbol resembling the flying lighthouse.
6. **Underground chamber:** Accessed through the existing sealed stairwell progression; contains the six impressions and prophecy inscription.
7. **Uncharted-village lead:** The caravan ledger marks a place absent from the group's map. Its location is not yet confirmed.

The forest should have a readable backbone: landing clearings converge toward the reunion area; the watchtower and old road act as navigation landmarks; the clue path branches to the monument/chamber; the caravan provides a separate route clue toward the uncharted village and the wider approach.

Do not turn every point into a waypoint beacon. Let skyline, path wear, water, lighting and landmarks guide players.

### Region D — Northern approach

**Map position:** Directly south/southeast of the forest's main old-road exit and north of Edrath's gate.  
**Role:** A transitional landscape that changes the feeling from wilderness to inhabited kingdom.

Suggested contents:
- An old paved road that becomes better maintained closer to Edrath.
- One or two roadside hamlets or farms, with ordinary daily activity.
- A patrol shelter or checkpoint with sightlines along the road.
- Signs of regular trade and seasonal repair.
- A clear view of the northern gate before the party reaches it.

The guards' unease should be grounded in local knowledge: this forest road is not a normal route for travellers, or the old route is officially neglected/closed. Which explanation is true remains an owner decision. Do not invent a definitive reason in the map.

### Region E — Edrath and its capital

**Map position:** South of the forest and northern approach, centred around a river valley.  
**Role:** First major social hub and the living political centre of the campaign.

The northern gate connects to **Gateward**, then the street network opens into the capital's older core and active commercial/civic districts. Districts should connect organically and share public spaces.

Working district layout (all names provisional):
- **Gateward:** northern gate, customs, patrols, caravan yards and travellers.
- **Old Quarter:** older stone streets, public wells, homes and layered architecture.
- **Market Ward:** merchants, workshops, food stalls and trade houses.
- **Civic Rise:** government offices, court and administration.
- **Lantern Precinct:** observatory, engineering workshops and light-related institutions.
- **Archive Close:** libraries, restricted records and scholars.
- **Riverside:** river trade, mills, warehouses, ferries and working neighbourhoods.

Suggested adjacency for blockout:
- Gateward opens south into Old Quarter and west toward Market Ward.
- Market Ward and Riverside share the main trade connection.
- Civic Rise sits on slightly higher ground overlooking the central districts.
- Lantern Precinct connects to Civic Rise and the outer engineering/workshop yards.
- Archive Close lies near Civic Rise but has quieter streets and controlled entrances.
- No district should be a sealed theme park; use mixed streets and believable transitions.

### Region F — Wider Edrathian realm

**Map position:** South and east of the capital, with routes extending toward uplands and borderlands.  
**Role:** Later campaign expansion and evidence that Edrath is one part of a wider world.

Reserve room for:
- Agricultural settlements and market roads south of the river valley.
- Eastern upland quarries, old passes and remote installations.
- River ports, ferry crossings and warehouse towns.
- First Age remains incorporated into newer settlements.
- Borderlands and diplomatic roads toward other states.

Do not create all of these as playable content now. Establish only their broad relationship to the capital and one another.

## 5. Travel graph — how regions connect

This is the current intended connection graph:

```mermaid
flowchart TD
    A["Neighbouring Kingdom<br/>departure city"] --> B["Flight Corridor<br/>flying lighthouse"]
    B --> C["Forest Landing Region<br/>six scattered landings"]
    C --> D["Northern Approach<br/>old road and patrols"]
    D --> E["Edrath Northern Gate<br/>Gateward"]
    E --> F["Edrath Capital<br/>living city districts"]
    F --> G["Wider Edrathian Realm<br/>farms, river towns, uplands"]
    A -. "land trade pass" .-> G
    G -. "future border routes" .-> H["Other territories"]
```

The dashed land route is a world-scale trade connection, not a Chapter One playable route. The first chapter uses the flight-to-forest-to-northern-gate chain.

### Chapter One route logic

```text
Flying lighthouse route
        |
        v
Six separate landing points
        |
        v
Search and reunion at shared camp
        |
        +----> Watchtower / map case
        |             |
        |             v
        |       Sealed stairwell
        |             |
        |             v
        |       Underground chamber
        |             |
        |             v
        |       Return to forest
        |
        +----> Old road / destroyed caravan
                      |
                      v
             Ledger: uncharted village
                      |
                      v
             Forest's southern exit
                      |
                      v
             Northern approach
                      |
                      v
             Edrath's northern gate
```

This diagram expresses progression already present in the prototype and the story plan. It does not force the village to be physically visited before Edrath; the ledger is a lead, not a newly confirmed destination.

## 6. Region streaming and playable-world construction

Use authored connected scenes/regions with explicit transitions. Avoid one giant seamless map for the initial Android target.

Recommended scene boundaries:
- `region_departure` — optional later; not required for the first playable slice.
- `region_flight` — opening sequence; can be a controlled set-piece.
- `region_forest` — the main Chapter One exploration space.
- `region_northern_approach` — a connected but separately loadable road/settlement region.
- `region_edrath_capital` — capital exterior with district sub-scenes/interiors loaded as needed.
- `region_edrath_countryside` — later expansion.

Transition rules:
- Use visible natural thresholds: ridge pass, forest road, gate arch, bridge, ferry or interior doorway.
- Save the party's entry point and shared chapter state before changing region.
- Keep the six players together during a region transition; do not let one client silently load a different chapter state.
- Keep a small overlap/arrival zone so loading does not place players inside collision geometry.
- Use simplified distant silhouettes for regions visible across a valley rather than rendering full distant scenes.
- Stream ambience and lighting transitions with the region, avoiding abrupt audio/visual cuts.

This is a production architecture recommendation, not implemented streaming code.

## 7. Navigation and scale rules for the first blockout

- The reunion clearing should be a memorable hub, not the geometric centre of every clue.
- At least two routes should lead away from camp so exploration feels like choice.
- The watchtower should be visible from one or more open clearings, but not necessarily from every point.
- The old road should provide the clearest long-distance orientation toward the northern approach.
- The caravan should be close enough to the old road to make sense as a trade wreck.
- The monument path should feel older and less maintained than the merchant road.
- Streams should reinforce the terrain slope and help players understand where the low ground is.
- Avoid long empty walks. A short travel segment should contain a landmark, decision, environmental story or comfortable rest point.
- Design the forest first for a six-person group moving together; avoid narrow single-file choke points unless they are deliberate story spaces.
- Every critical clue must remain findable without requiring a player to notice a tiny object on a phone screen.

## 8. Edrath capital blockout order

When the capital milestone begins, build the city in this order:
1. Establish the river, main gate, primary street spine and skyline silhouette.
2. Block out Gateward and its connection to Old Quarter.
3. Add Market Ward and Riverside so the city feels economically alive.
4. Add Civic Rise, Lantern Precinct and Archive Close as connected civic/knowledge spaces.
5. Populate a small number of readable public interiors (tavern, workshop, office, archive room).
6. Add optional alleys and residential courtyards only after navigation is clear.

The capital should feel dense and inhabited without being enormous. Use layered sightlines, courtyards, bridges and street bends to create depth at mobile scale.

## 9. Edrathian technology and historical layers

Edrath's technology should be recognisably engineered, not generic magic with metal decoration. It has practical uses in transport, civic life, communication, construction, medicine and research.

### Technology layers
1. **Everyday craft:** metalwork, water power, mechanical clocks, printing, lenses, surveying tools and skilled construction.
2. **Established Edrathian engineering:** efficient mechanisms, precision instruments, advanced navigation, durable materials and sophisticated public infrastructure.
3. **Restricted systems:** devices that manipulate light, sound, orientation, stored patterns or spatial relationships in ways other nations cannot reproduce. Their operation is observable, but their theory is disputed.
4. **Pre-crown relic systems:** structures and machines older than the current kingdom. Some still function. Edrath may maintain or interface with them without understanding their origin.

### Design rules
- Give every technology a visible purpose, operating constraints and maintenance needs.
- Show workshops, technicians, supply chains, failed prototypes and public infrastructure.
- Avoid making every device a weapon.
- Do not make Edrath omnipotent; technology has costs, gaps, political restrictions and failure modes.
- Keep the origin of the oldest systems unresolved.
- Do not confirm that the Presence powers, built or controls these systems.

The four broad eras—First Age, Age of Silence, Age of Crowns and Present Age—should leave physical layers in foundations, roads, reused buildings, sealed entrances, fortifications and current repairs.

## 10. Open decisions and canon protection

These remain open and must not be silently finalised:
- Neighbouring kingdom name, capital and political system.
- Exact national borders and whether the Northwall ridge is a border.
- Edrath's capital name, coastline and final river course.
- Exact map scale, travel durations and flight corridor.
- Precise landing coordinates and whether the flying lighthouse was destroyed, displaced or taken.
- Why the northern forest road is unusual to Edrath's guards.
- The actual location/existence/status of the uncharted village.
- The final district names and which technology is public or restricted.
- Any relationship between ancient systems and the Presence.

The Presence, the extra footprints, the distant silhouette, the missing village and the lighthouse's final fate remain mysteries. Geography should give players places to investigate, not answers.

## 11. Production milestones

**Atlas A — spatial foundation (this document):**
- Relative positions and orientation.
- Major terrain and water logic.
- Region adjacency and travel graph.
- Chapter One route logic.
- Scene/streaming boundaries.
- Provisional decisions clearly labelled.

**Atlas B — Chapter One playable geography:**
- Forest subregion layout with path widths, landmarks, sightlines and elevations.
- Northern approach route and gate checkpoint.
- Player-scale travel timing, group movement and mobile navigation test.
- Reconcile every existing forest clue/marker with the blockout.

**Atlas C — Edrath capital:**
- Street network, district adjacency, river crossing and skyline.
- Functional public spaces and a few interiors.
- Clear entry from northern gate.
- One countryside exit proving the capital connects to the realm.

**Atlas D — wider realm:**
- Add only routes and regions required by later chapters.
- Keep border, trade and travel logic consistent with this atlas.


## 12. Existing forest prototype — source-coordinate audit

These are **actual current prototype coordinates** read from `scripts/main.gd`, not final world geography.

### Coordinate convention
- X increases east; negative Z is provisionally north (the default camera sits on positive Z and looks toward negative Z); Y is vertical.
- Ground collider: 90 × 90 units centred at origin, approximately X/Z -45 to +45.
- Player spawn: `(0, 1, 5)`; reunion camp root: `(0, 0, 0.6)`.

### Surface landmarks

| Element | Current coordinate | Notes |
|---|---:|---|
| Player spawn | (0, 1, 5) | South side of camp clearing |
| Reunion camp | (0, 0, 0.6) | Shared gathering point |
| Broken Survey Marker | (4, 0, -5) | First clue |
| Old Watchtower | (0, 0, -12) | North of camp |
| Sealed Stairwell | (4.5, 0, -16) | Near watchtower |
| Unfamiliar Footprints | (-7, 0, -15) | Second clue |
| Caravan wreck | (-5.5, 0, -28) | Further north along old trail |
| Crew search 1 | (-13, 0, -4) | West/northwest |
| Crew search 2 | (14, 0, -9) | East/northeast |
| Crew search 3 | (-18, 0, -20) | Outer west/northwest |
| Crew search 4 | (16, 0, -27) | Outer east/northeast |
| Crew search 5 | (1, 0, -35) | Far north |

### Local top-down sketch (not to scale)

```text
                              NORTH (-Z)
                                  ^
         WEST (-X)                |                 EAST (+X)
      Crew 3                      |           Crew 4
     (-18,-20)                    |          (16,-27)
          Footprints              |      Caravan wreck
            (-7,-15)              |        (-5.5,-28)
                  Watchtower      |  Crew 5 (1,-35)
                   (0,-12)        |
            Stairwell (4.5,-16)   |
 Crew 1 (-13,-4)  Survey marker   |      Crew 2 (14,-9)
                    (4,-5)        |
                    CAMP (0,0.6)  |
                    SPAWN (0,5)   |
                                  v
                              SOUTH (+Z)
```

The current seeded tree scatter is not yet arranged around designed trails; this sketch is a coordinate aid, not a finished path plan.

### Underground chamber transition — important shortcut

The current prototype does **not** physically connect the surface stairwell to the underground room. The interaction handler teleports the player to approximately `(0, -6, -45)`; the chamber geometry is centred around `(0, -7.5, -45)`. Its exit teleports the player back to `(4.5, 1, -11)`, near the watchtower.

This is a source-observed implementation shortcut, not the intended final spatial architecture. During the authored blockout, choose either a true traversable stair/shaft or a separately loaded interior with a deliberate transition. Preserve the story sequence and chamber's relationship to the watchtower.

### Source audit notes
- The five crew markers are separate from the player's sixth starting landing.
- The chamber's separate Y/Z coordinates and scripted teleport are recorded so nobody mistakes them for a continuous cave tunnel.
- The 90 × 90 ground is a prototype footprint, not an approved final forest size.


## 12. Northern approach greybox preview — 2026-12-06

A first separate Godot preview now exists for Region D:
- Scene: `scenes/northern_approach_preview.tscn`
- Builder: `scripts/northern_approach_preview.gd`
- The road runs generally south from the forest-facing northern edge (local Z -58) toward a distant, provisional Edrath north-gate silhouette (local Z +62).
- The terrain uses a low-resolution rolling height field with static triangle collision.
- The road is visually wider and more maintained toward the gate; three simple roadside buildings, a patrol shelter/checkpoint and the distant gate establish the region's intended hierarchy.
- The scene is a separate preview only. It is not yet connected to the forest exit, has no NPCs, dialogue, patrol behaviour, interiors, final gate design or confirmed settlement names.
- Coordinates are local to this preview and are not the atlas's normalized world coordinates. They are greybox metres for a future connection pass.

This makes the northern approach more than a paper concept, but does not complete the connected Chapter One map. The next integration step must align the forest's southbound exit at its local Z +41 edge with the approach's northern entry, then establish an explicit party-safe region transition.


## 13. Forest-to-approach connection — 2026-12-06

The northern-approach scene can now run in two modes. Standalone mode is retained for its own camera/environment preview. The main forest scene instantiates it in embedded mode, with the region root offset +100 units on Z. The forest's southern trail ends at approximately Z +41; the approach roadhead begins at approximately Z +42. Embedded terrain begins at world Z +46 so the two terrain meshes meet at the forest's existing +45 boundary without a broad overlap.

The connection is currently a continuous greybox in one scene, not a streamed region transition. Party-safe scene handoff, boundary polish, NPCs and the final gate approach remain open work.


## Northern gate and first Edrath street — provisional map update

The northern approach now continues through an open central gate passage into a small first-street blockout. Provisional landmarks beyond the gate are the North Gate Inn, Crown Road Workshop, Edrath Storehouse and a market stall. A guard, seller and workshop hand establish that the city is inhabited and functioning. These are greybox placements, not a completed or fully navigable city map; district boundaries and routes beyond this entry street remain provisional.


## Edrath north ward expansion — 2026-12-06

The connected approach now extends beyond the first entry street into a second provisional stretch of the northern ward. The road and terrain continue to local Z +235, with the road centreline authored through Z +220. New greybox structures are placed to either side of the road corridor:

- Crown Registry — a civic administration/service building.
- Lanternwright Hall — a craft/workshop landmark supporting the Crown's road-lantern network.
- North Quarter Residence and Mason's Residence — additional residential shells.
- North Ward Public Well — an inspectable shared civic landmark with a solid collision body.
- North Ward Civic Noticeboard — an inspectable source of ordinary civic notices and future quest hooks.
- Crown road lantern posts — repeated street fixtures with pole collision and emissive housings.

These additions establish the beginning of a connected district rather than a complete city. All buildings remain simple greybox shells; there are no furnished interiors, working services, animated crowds or NPC schedules yet. The central road corridor is intentionally kept open. Check collision clearances, terrain alignment, road continuity and mobile performance in a Godot runtime walk-through before treating the blockout as accepted.


### North ward building interaction and facade pass — 2026-12-06

Every named roadside and north-ward building shell now registers with the shared interactables group and returns a location-specific inspection description. The descriptions establish ordinary civic functions and small world details for the inn, workshop, storehouse, registry annex, lanternwright hall, homes and roadside hamlet buildings. This is inspection/lore only; it does not yet create enterable interiors, services, inventories or quest state.

The shared greybox house kit now includes a roof ridge, framed doorway, handle, window lintels, entry step, chimney and a visible building nameplate. The entry step and chimney have collision helpers in addition to the main house shell. These are still blockout-scale details and need a runtime collision/visual pass.


### Civic and craft fixtures — 2026-12-06

The north ward now includes two small inspectable work fixtures:
- **Crown Registry Petition Chest** beside the Registry annex, with a brass-edged lid, Crown seal and collision.
- **Lanternwright Workbench** beside Lanternwright Hall, with a tool rack, spare lantern housing, fittings tray and collision.

Both use the shared interaction/inspection system and carry descriptions that reinforce the ward's ordinary civic workflow. These remain static greybox props: the chest does not accept items, and the workbench does not yet craft or repair equipment. Their placement is outside the central road corridor. Visual spacing, collision reach and mobile readability still require a Godot walk-through.


## Current Edrath north-ward implementation checkpoint — 2026-12-06

The connected northern-approach source currently extends from the forest-side roadhead through the north gate and into a provisional north-ward street block. Implemented landmarks include the North Gate Inn, Crown Road Workshop, Edrath Storehouse, market stall, Crown Registry, Lanternwright Hall, North Quarter Residence, Mason's Residence, North Ward Public Well, North Ward Civic Noticeboard, Crown road lanterns, the Registry Petition Chest and Lanternwright Workbench. The approach also contains roadside hamlet shells, patrol shelter/signpost and three inspectable citizen placeholders.

The Registry chest and Lanternwright workbench are static, inspectable set dressing with collision; their descriptions imply civic/craft activity but do not implement petition processing, crafting, repairs, inventory, quests or services. The named building shells use the shared interactable contract and a common provisional facade kit. The Blender generator is an authored-art pipeline starting point, not an imported asset: no generated GLB is currently present in Godot, and the scene continues to use procedural greybox geometry.

**Verification boundary:** implementation source commit `902d632695f97b65036587a5f2ded1548f463516` passed Actions run #47660971025, including repository checks and Godot 4.4.1 import/headless scene launches. Visual inspection, collision traversal, Android export and Samsung Galaxy A04s performance remain untested. The north ward is a connected district blockout, not a completed capital or full kingdom.
