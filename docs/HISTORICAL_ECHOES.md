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

## Return to the main story

When the echo ends, the forest returns to its ordinary state. The player's journal records what they experienced, but the main campaign history remains intact. A small persistent clue (for example, an unfamiliar coin impression or a line in the journal) can acknowledge the encounter without turning it into a mandatory key.

## Tone and presentation

- The echo begins with an ordinary forest soundscape briefly losing its ambience; distant voices and movement emerge before the figures become visible.
- Use restrained visual distortion: light, dust, silhouettes and environmental overlap. Do not make the scene look like a generic portal.
- Historical dialogue should be original writing, not copied quotations from historical texts or modern adaptations.
- Brutus's voice must be an original fictional interpretation. No one knows what he actually sounded like.
- Keep the encounter optional, concise, and respectful of the historical record while clearly labelling the interactive intervention as alternate history.

## Audio production

Preferred workflow: write and approve the dialogue first, then create original synthetic character voices with a suitable connected TTS/voiceover service. Store generated audio as project assets with documented usage rights and keep text fallbacks/subtitles. Do not depend on a live voice service at runtime.

Potential voice palette:
- Brutus: composed, educated, controlled under pressure; not a theatrical villain.
- Roman soldier: practical, alert, restrained.
- Echo ambience: distant overlapping voices, wind and a short tonal shift; no copied film/game score.

## Implementation order

1. Confirm the historical scene's exact point in time and final dialogue.
2. Add this as a standalone narrative design before touching the main forest scene.
3. Build a small greybox clearing and trigger volume, with a safe exit and no forced combat.
4. Implement the three choices and local journal outcome.
5. Add original placeholder dialogue/subtitles; only integrate generated voice files after licensing and quality checks.
6. Test solo and with a small party before adding more historical echoes.

## Open design decisions

- Whether the event is explicitly tied to the aftermath of Philippi or is a deliberately fictional earlier encounter during the campaign.
- Whether the echo's direct address is to the character, the camera/viewpoint, or subtly to the player.
- Whether the first discovery is fully random or placed along an optional forest detour.
