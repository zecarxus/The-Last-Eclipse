# Historical Echoes — Design Proposal

**Status:** Approved direction from the project owner; narrative design only. No playable quest, historical character model, voice asset, or branching quest code has been implemented yet.

## Core idea

The forest can contain rare **Historical Echoes**: moments from another time that become visible and briefly interactive. They are not ordinary ghosts, dreams, or conventional flashbacks. The world around the player seems to overlap with a real historical moment, while the forest remains faintly visible underneath.

This is a deliberate fourth-wall-adjacent effect: an echo may notice that the player does not belong in its time, or address the viewpoint in a way that feels unusually direct. Keep it subtle and unsettling rather than turning the game into comedy or making every historical figure aware they are in a game.

## First candidate: The Last Witness

A forest clearing becomes the stage for an echo connected to Marcus Junius Brutus and the conflict with Mark Antony's forces. The scene is a **fictional alternate-history encounter**, not a claim that the player can change the documented past.

Historical grounding:
- Brutus was defeated at Philippi in 42 BCE.
- Mark Antony was among the victorious opposing leaders.
- Brutus later died after the defeat; ancient accounts describe Strato as assisting him.
- Strato did not kill Brutus as an enemy combatant. Avoid presenting that as the historical sequence.
- The encounter should not depict Brutus's death. Focus on the tense earlier moment and the player's choice.

### Speaking cast and voice direction

The project owner has explicitly chosen a **full Shakespearean style** for the scene: elevated Elizabethan diction, verse-like rhythm where it suits the moment, rhetorical turns, wit, solemn speeches and period-flavoured insults. It must remain original writing; do not copy Shakespeare's existing lines. Every NPC who speaks receives a distinct original synthetic voice.

Provisional speaking roles:
- **Brutus:** measured, educated, dignified and controlled under pressure. His intelligence should come through in what he chooses not to say.
- **Antony's field commander:** persuasive, politically alert and quietly intimidating. Antony himself need not appear or speak; do not add him merely for name recognition.
- **Roman soldier A:** alert and practical, with a younger or less seasoned delivery.
- **Roman soldier B:** more experienced, wary and economical with words.

Only characters with actual dialogue receive voice assets. If the final scene has additional speaking NPCs, each gets a distinct voice identity rather than sharing Brutus's voice. Non-speaking background soldiers do not need generated dialogue.

Voice production plan:
1. Finish and approve the complete scene script, including optional choice branches and all NPC lines.
2. Cast and audition suitable HeyGen public voices for each role; do not generate final audio before the user approves the voice choices and script.
3. Generate each approved role's lines as separate audio assets, keeping consistent voice settings across that character's lines.
4. Add subtitles and text fallbacks; keep audio local in the game rather than requiring live TTS at runtime.
5. Record the service, voice selection, generation date and usage-rights information in an asset manifest.

Brutus's voice is an original fictional interpretation. No one knows what he actually sounded like. Avoid imitating a specific actor or copying dialogue from historical dramas.

## Discovery and party structure

- One of the six mercenaries may discover the clearing while exploring. Do not make this a mandatory Chapter One objective.
- The discoverer triggers the echo and receives the first choice. Nearby companions may step into the scene and participate, but players elsewhere are not teleported or locked out of their own exploration.
- The scene is a contained local event. It should not rewrite the campaign's main timeline or require all six players to be present.
- If the party is small or only one player is present, all required choices and outcomes remain available.

## Player choices

1. **Intervene:** help Brutus's small group evade an advancing force. Brutus recognises the stranger's courage and offers a brief, memorable compliment. The player does not defeat an army or rewrite the historical outcome; the echo bends around the intervention and continues toward its known ending.
2. **Observe:** remain hidden and witness the scene. This reveals more historical context and a different journal entry.
3. **Walk away:** leave the clearing. The echo fades without punishment; the player may be able to return later.

The intervention should be a short stealth/rescue/extraction encounter, not a large battle simulation. Avoid making historical violence the reward. The emotional reward is being noticed by a person from another age and receiving a line that feels impossible in the present.

## Future side-quest ideas — parked

The owner has chosen to include **The Last Witness only** for now. The following two concepts are retained solely as private brainstorming notes; they are not approved quests, are outside the current implementation scope, and must not be built unless the owner later chooses them. The owner will think about what the other two crew members might experience.

### Candidate 2: The Bell That Rang Twice

A lone bellkeeper appears in a forest hollow that briefly overlays with a settlement from another age. The bellkeeper insists the village has already been evacuated, yet a second bell keeps answering from somewhere beyond the trees. The player can help search for the source, tell the keeper to leave, or remain and listen. The echo's mystery is whether the second signal is a warning, a memory, or something imitating the village.

Possible reward: a journal entry and a faint bell tone that can be heard once later in the ordinary forest. No mandatory item or main-story key.

### Candidate 3: A Name Left Out

An exhausted clerk or archivist is seen preparing a register while an unseen authority demands that one person's name be removed. The player can ask why, help preserve the missing name, or refuse to interfere. The scene is about memory, complicity and the cost of being recorded—not a combat encounter. The clerk may notice the player and ask whether a name can truly be erased if someone still remembers it.

Possible reward: a short written fragment whose meaning changes depending on the player's choice. It may echo the game's larger theme of a world made to forget, but must not explain the central mystery outright.

### Distribution across the crew

- The Last Witness is not permanently locked to one character or inventory role. Any eligible crew member may discover it.
- The game may gently vary which crew member first notices an echo, but never permanently lock an echo behind a character or inventory item.
- Nearby companions can join; distant players are not forcibly moved.
- Track each echo's discovery and outcome separately so one player's choice does not silently erase another player's opportunity.
- Keep The Last Witness optional and independent of the main campaign's critical path.

## Return to the main story

When an echo ends, the forest returns to its ordinary state. The player's journal records what they experienced, but the main campaign history remains intact. A small persistent clue (for example, an unfamiliar coin impression or a line in the journal) can acknowledge the encounter without turning it into a mandatory key.

## Tone and presentation

- The echo begins with an ordinary forest soundscape briefly losing its ambience; distant voices and movement emerge before the figures become visible.
- Use restrained visual distortion: light, dust, silhouettes and environmental overlap. Do not make the scene look like a generic portal.
- Historical dialogue should be original writing, not copied quotations from historical texts or modern adaptations.
- Keep the encounter optional, concise, and respectful of the historical record while clearly labelling the interactive intervention as alternate history.
- Use the full Shakespearean / Elizabethan register requested by the owner, with distinct rhetorical styles for each character. Prioritise speakable rhythm and clear meaning over forced rhyme.

## Audio production

Use original synthetic character voices with documented usage rights and keep text fallbacks/subtitles. Do not depend on a live voice service at runtime. The connected HeyGen integration supports voice discovery and text-to-speech; it can be used after the user approves the scripts and cast. Do not spend generation quota on unapproved alternate takes.

## Implementation order

1. Confirm the historical scene's exact point in time and final dialogue.
2. Write and approve the complete Shakespeare-inspired script and speaking cast.
3. Audition and approve one distinct voice for each speaking NPC.
4. Generate the approved lines and add subtitles/text fallbacks.
5. Build a small greybox clearing and trigger volume, with a safe exit and no forced combat.
6. Implement the three choices and local journal outcome.
7. Test solo and with a small party before adding more historical echoes.
8. Do not develop the two parked ideas unless the owner explicitly brings them back into scope.

## Open design decisions

- Whether the event is explicitly tied to the aftermath of Philippi or is a deliberately fictional earlier encounter during the campaign.
- Whether the echo's direct address is to the character, the camera/viewpoint, or subtly to the player.
- Whether the first discovery is fully random or placed along an optional forest detour.
- Final speaking cast and exact number of voices after the script is written.
- Whether the two additional quest seeds should remain forest echoes or one should occur in another region.
