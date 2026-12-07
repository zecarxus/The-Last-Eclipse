# The Last Eclipse — Game Design Document

**Document status:** Living design brief  
**Genre:** Dark-fantasy cooperative adventure / exploration RPG  
**Players:** 2–6 players in private co-op sessions; unselected protagonists are planned as story companions  
**Target campaign length:** At least 2 hours for the main route; 2–6 hours with optional exploration and side content
**Primary platform:** Android  
**Design principle:** Build a coherent, atmospheric, playable experience in small tested slices. Do not confuse planned features with implemented features.

## 1. High concept

Six mercenaries from a neighbouring kingdom are sent to Edrath, a functioning kingdom known for ancient knowledge, unusual engineering and carefully guarded inventions. Their journey begins aboard a flying lighthouse: a literal lighthouse-shaped vessel with a glowing lantern at its crown, four windmill-like rotating flight mechanisms, and gliding boats secured beneath it.

The vessel is based on fragments of Edrathian flight technology that leaked beyond the kingdom. The neighbouring kingdom copied what it could understand, but its engineers do not fully understand the original system. During the journey, the lantern flickers, instruments fail and an unnatural darkness interrupts the flight. The six escape in the attached gliders and land at scattered points in a forest.

They reunite, cross the forest, discover evidence that does not fit the maps or local accounts, and eventually reach Edrath. The kingdom is not a dead wasteland: people work, trade, govern, argue, celebrate and carry on with ordinary lives. Beneath that normality is a mystery called **the Presence**.

## 2. Player experience goals

- Feel like six friends undertaking one shared journey, not six disconnected solo campaigns.
- Move between ordinary human moments, exploration, mystery and consequential decisions.
- Let players investigate and form theories without immediately confirming every explanation.
- Make the world feel inhabited and historically layered.
- Make choices matter through relationships, information, access and later consequences.
- Preserve readability and responsive controls on phones.
- Use cinematic moments sparingly so that exploration remains player-driven.

## 3. Design pillars

### A. Mystery through contradiction
The Presence is not explained too early. Clues can disagree: altered records, memories that do not match, people recognising strangers, buildings that appear different on a return visit, voices with uncertain origins and locations missing from maps.

### B. A living kingdom
Edrath contains markets, homes, guards, officials, merchants, religious spaces, workshops and ordinary routines. Gothic structures and supernatural unease exist alongside everyday life.

### C. Six-player cooperation
The six characters begin with narrative roles, not rigid classes or personality restrictions. The game should reward discussion and shared investigation without requiring every player to be online for every minute of the campaign.

### D. Consequences that accumulate
The world remembers player decisions. Faction standing, NPC trust, access to information, available contracts and later scenes can change. Consequences should be understandable in hindsight, not arbitrary punishment.

### E. Mobile-first craft
Readable UI, scalable effects, controlled scene complexity, quality presets and performance profiling are requirements from the beginning.

## 4. Player roles

These are starting narrative functions, not locked classes:

1. **The organiser** — the user's starting role; helps keep the group moving and decisions coordinated.
2. **The pilot** — understands the flying lighthouse and its imperfect copied systems.
3. **The negotiator** — helps the group navigate people, bargains and tense conversations.
4. **The veteran** — brings experience of dangerous journeys and mercenary work.
5. **The researcher** — notices historical, technical and archival inconsistencies.
6. **The unpredictable one** — questions assumptions and may approach problems from unexpected angles.

All players should still be able to explore, talk, investigate and participate in core gameplay.

## 5. Core gameplay loop

1. Arrive in a location and understand its immediate situation.
2. Talk to people, inspect places and gather clues.
3. Compare evidence and decide what the group believes.
4. Choose a contract, route, alliance or investigation.
5. Complete the objective through exploration, dialogue, puzzle-solving or fictional fantasy encounters.
6. Return to the world and see how people and factions respond.
7. Unlock new information, places or consequences.

## 6. World structure

The first playable release should not attempt a seamless enormous open world. Use connected, deliberately authored spaces:

- Forest landing region: the first exploration area and tutorial space.
- Forest watchtower and underground room: early evidence and environmental storytelling.
- Northern approach and gates of Edrath: first major checkpoint.
- Edrath hub: a dense, explorable settlement with shops, taverns, officials and faction contacts.
- Later regions: added only after the initial loop is fun and stable.

Loading boundaries can be hidden behind gates, travel, interiors or cinematic transitions.

## 7. Activities and contracts

Contracts should reveal character, history or the Presence rather than exist only as unrelated errands. Initial concepts:

- **The Silent Noble** — investigate a noble whose household insists that a person with that name never existed.
- **Dragon's Inheritance** — recover an egg from an old nesting ground; the objective should create a meaningful ethical choice about its future.
- **Knowledge Leaks** — trace the movement of copied Edrathian designs and decide what knowledge should be shared.
- **The Exiled Commander** — find an exiled former commander and learn why official records describe the exile differently.
- **Missing Light** — investigate a light source or signal that appears in a place where no structure is recorded.

These are concept briefs, not final quest scripts. Each needs an objective, clues, NPCs, possible approaches, consequences and links to the main mystery.

## 8. Social and multiplayer features

### Session model
- Private, invite-only sessions for up to six players are the initial target.
- No public matchmaking is required for the first release.
- A host-authoritative model is the initial design candidate; test it before committing to a production networking architecture.
- Save data must distinguish shared world state from player-specific settings and preferences.

### Text chat
- Session text chat is planned.
- Messages should be limited to the active private session.
- Provide basic moderation controls such as mute and block.
- Do not log or retain chat content unnecessarily.

### Voice chat
- Optional voice, separate from gameplay state replication.
- Initial target: stable party voice, not proximity voice.
- Controls: push-to-talk, mute self, mute individual players and master voice toggle.
- Proximity voice is a later enhancement after reliability, latency and Android device support are proven.
- Select a provider/transport only after checking Android support, cost, privacy terms and integration effort.

## 9. Accessibility and comfort

- Adjustable sensitivity and camera settings.
- Text size and contrast options.
- Subtitles for all voiced story dialogue.
- Separate volume controls for music, ambience, effects and dialogue.
- Voice chat must be optional and easy to disable.
- Avoid flashing effects and provide alternatives for important audio cues.

## 10. Audio direction

Audio should move between wonder, companionship, unease and revelation. Use separate authored cues for music, ambience, dialogue/TTS, sound effects and silence.

Soundtrack planning notation:

`{Use [music_name] — [location/context] — [duration] sec}`

Known reference tracks supplied by the project owner:
- "Hide" — Dorian Concept (including the mentioned CS01 version possibility).
- "Brutus" — The Buttress.
- "Around the World" — ATC.
- "The Drive" — Resident Evil 4 / Capcom.

These are references/placeholders only. No recording is included in the repository. There is no general short-duration exemption for copyrighted music in a commercial game. Obtain written game-use rights or replace a cue with original/licensed music before distribution. The desired broad mood can guide original composition, but do not copy a protected recording or distinctive melody.

## 11. Visual direction

- Dark-fantasy atmosphere that feels dark, soothing, uncanny and comfortable rather than relentlessly frightening.
- Quiet beauty, visual rest, warm accents and ordinary inhabited spaces should contrast with subtle supernatural unease.
- Ancient stone, weathered timber, practical objects, warm inhabited interiors and controlled supernatural anomalies.
- Strong silhouettes and readable landmarks.
- Prefer cool forest tones, soft mist, selective warm practical light and restrained environmental motion; avoid constant jump-scare framing, excessive bloom and saturated neon.
- Lighting, fog and particles should support mood but remain scalable on mobile.
- See `docs/VISUAL_DIRECTION.md` for the current art-direction guide.
- The flying lighthouse must read as a lighthouse first: lantern above, four rotor-like mechanisms, gliding boats attached below.
- Avoid relying on expensive effects to create visual quality. Composition, materials, animation, sound and art direction matter as much as polygon count.

## 12. Scope discipline

The first vertical slice should prove:
- A controllable character in one compact forest area.
- Camera and mobile input.
- A small number of interactable clues.
- A short beginning-to-end objective.
- Stable frame pacing on target Android hardware.

Only then expand to six-player networking, persistent world state, chat and voice in deliberate stages. A feature is not complete because code exists; it is complete when it has been run and tested on target devices.

## 11. Character-specific inventories and communicators

Each of the six protagonists has a distinct starting field kit that reflects their narrative role. All six also carry a Whisper-link communicator tuned to the crew's expedition band. The devices are visible in the current placeholder character models and appear in the inventory registry. They are not yet connected to voice chat.

The current forest HUD includes a read-only roster inventory viewer. Item pickup, use, transfer, shared storage, saving and network synchronisation remain future systems. See `docs/CREW_INVENTORIES.md`.

## 12. Campaign duration and sequel structure

The campaign target is 2–6 hours: a 2–3.5-hour main route, extended by optional exploration, conversations, contracts and alternate puzzle solutions. It should support 2–6 human players; critical puzzles must remain solvable with two players and must not require all six human players to be online simultaneously.

The first game builds toward a ritual encounter in which the crew glimpses a being hidden by light, photographs it and is pursued. The escape route leads to an abandoned castle. At least one of the six is unable to leave Edrath by the ending, setting up The Last Eclipse 2. This is a narrative target, not an implemented campaign.


## 2026-12-07 — Owner-directed character, controls and entry progression

The player character should visually read as a grounded fantasy knight/adventurer rather than a robotic primitive humanoid. The six protagonists should eventually have distinct silhouettes and equipment, with their individual identities still owner-directed. Edrath guards and soldiers should read as knights; other NPCs should vary between visible faces and hooded/helmeted/masked appearances.

Mobile input should move toward a landscape controller-inspired touch layout similar in logic to Xbox/cloud-gaming controls: left movement stick, right camera-look area and a prominent A/B/X/Y action cluster. Suggested initial mapping is A interact, B back/cancel, X inventory/crew pack and Y journal/field notes; mapping remains configurable and can change with gameplay. Physical gamepad support is desirable where Android/Godot support permits, but touch remains primary.

The forest should be substantially larger and denser, with varied tree families, layered natural detail and authored Blender-built structures/props. The reunion barbecue is not a fixed pre-existing forest prop: the six must first reunite, then deploy and assemble their portable camp kit at the actual reunion location.

The party must not be welcomed into Edrath automatically. Main-gate entry is restricted on first arrival; a quest or investigation must reveal a credible covert route. The precise quest chain and route remain open for the owner to define. See docs/OWNER_DIRECTED_REWORK.md for acceptance criteria.
