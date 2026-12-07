# SIDE QUEST COLLECTION — HISTORICAL ECHOES & THE LITTLE DRAGON

**Status:** Owner-approved concepts; design documentation only. None of these quests, dragon taming, mounts, or historical-vision systems are implemented yet.
**Scope:** Six optional side-quest encounters distributed through the campaign. They should deepen the world's themes without replacing or interrupting the main Presence mystery.

## Design premise

These encounters are unusual visions or temporal echoes discovered during exploration. They should feel like the player has found a moment that does not belong to the present. Avoid turning them into routine fetch quests. Each encounter needs a distinct location, visual language, short playable sequence, and a clear optional interaction boundary so the main campaign can continue if the player declines or misses it.

Historical encounters are fictionalised story scenes, not claims that the game depicts every historical detail accurately. Use original dialogue and staging. Do not reproduce protected dialogue, music, or visual assets from films, games, or other adaptations.

## Side Quest 1 — Brutus: The Weight of a Decision

**Owner's anchor:** The player sees Brutus in a historical vision. This is the first side quest already discussed.

The encounter should stage a dramatic moment around Brutus and the political/human consequences of divided loyalty. The player observes the event through the vision mechanic and can investigate contextual details. The vision should invite questions about duty, betrayal, public good and personal conviction rather than giving the player a simplistic verdict.

**Open design work:** Confirm which historical moment and which supporting figures are intended before scripting dialogue. The earlier concept mentioned Brutus and Strato/Antony; their exact roles and chronology must be checked before finalising the scene.

## Side Quests 2–5 — The Little Dragon: A Four-Part Companion Arc

**Owner's anchor:** The player discovers a baby dragon inspired by the small dragon familiar from Clash of Clans. The player may choose to approach and tame it. A successfully tamed dragon grows into a rideable companion. The owner's note specifies two riders on each grown dragon.

**Originality boundary:** Treat Clash of Clans as a high-level reference for the idea of a recognisable baby dragon companion only. Create an original dragon species, silhouette, face, colours, animations, sounds, name and lore. Do not copy the game's dragon model, textures, iconography, exact proportions or other protected assets.

**Proposed progression across Side Quests 2–5:**
1. The player finds the young dragon in a place that explains why it is alone, without making it a disposable collectible.
2. The player can choose to approach, observe, offer help and build trust. Taming should be earned through patient interaction and a small readable gameplay sequence, not a single instant button press.
3. The player may leave it alone. Declining must not punish or block the main story.
4. If tamed, it becomes a persistent companion and can appear at suitable later camp/settlement moments.
5. It grows over campaign time or through story milestones. Do not make it grow instantly just because the quest ends.
6. Once grown, it becomes rideable. The intended design is two riders per grown dragon, enabling one player to pilot while a second rides as passenger. Define seating, boarding, dismounting, camera and co-op ownership rules before implementation.
7. If the party has multiple grown dragons, each dragon should support the same two-rider arrangement. Do not assume every player can own a dragon or that the world needs six dragons; the acquisition and population balance remain to be designed.

**Gameplay and care requirements:** The dragon needs readable trust states, safe follow distance, recall/companion behaviour, a non-combat identity, and clear limits in interiors, narrow paths and low ceilings. Mount flight or ground traversal capabilities, stamina, speed, combat use, breeding, and exact growth duration are undecided. Do not promise flight until performance, map scale and multiplayer synchronisation are designed.

**Emotional goal:** The creature should feel like a living companion the player chose to trust, not a mount vending machine.

Side Quests 3, 4 and 5 continue this same baby-dragon storyline rather than introducing separate historical figures or unrelated visions. Their exact events are still open: they could represent further stages in discovering, building trust with, protecting and growing the companion, but do not lock in specific quest plots without the owner's approval. Keep the same original dragon design and continuity throughout all four quests.

## Side Quest 6 — Napoleon: “There's Nothing We Can Do”

**Owner's anchor:** The player encounters Napoleon in a historical vision associated with the famous “There's nothing we can do” moment. The player can either interfere or refrain from interfering.

**Structure:**
- Establish the scene and its stakes before the choice. Let the player understand what they are witnessing without turning the scene into a history lecture.
- Offer two clear paths: **Interfere** or **Stand Back**.
- Interference should alter the vision's immediate events or the player's understanding of it. It must not casually rewrite the entire real-world historical timeline or create continuity-breaking consequences for the main campaign.
- Standing back preserves the scene as witnessed and may reveal different contextual details.
- Both choices should be valid; neither is labelled the morally correct answer.
- The aftermath should connect to the campaign's themes of agency, inevitability, memory and whether an observer can change an echo.

**Historical accuracy gate:** Confirm the intended Napoleon event and source for the quoted phrase before writing the final scene. Do not invent a specific battle, date, location or surrounding dialogue from the phrase alone.

## Shared implementation principles

- All six are optional side content; the main campaign remains completable if a player never discovers them.
- Use the existing field-evidence / plate-camera concept as a possible framing device, but do not force every encounter to use the exact same mechanic.
- Make co-op participation inclusive: one player may trigger a vision, but all connected players should receive a clear shared state and a chance to observe or participate.
- Keep critical choices host-authoritative once multiplayer choice synchronisation is implemented.
- Provide readable subtitles and visual cues; voice chat must never be required to understand or complete a quest.
- Persist quest discovery, choice and dragon relationship state in the future save system.
- Avoid one-time missable choices that permanently punish a player without clear warning.
- Record source research for historical scenes and licence/attribution for every external asset.

## Current status and next design decisions

- [x] Owner established Brutus as Side Quest 1.
- [x] Owner established the baby-dragon taming and two-rider grown-mount concept as Side Quest 2.
- [x] Owner clarified that Side Quests 3–5 continue the same baby-dragon concept from Side Quest 2.
- [x] Owner established the Napoleon vision and interfere / stand-back choice as Side Quest 6.
- [ ] Confirm the exact Brutus historical moment and supporting figures.
- [ ] Confirm the Napoleon moment and historical source behind the phrase.
- [ ] Define the dragon species' original appearance, temperament, growth stages and mount capabilities.
- [ ] Choose the settings/themes for Side Quests 3–5.
- [ ] Design quest triggers, branching outcomes, save data and co-op synchronisation.
- [ ] Implement and test each quest as a separate vertical slice.
