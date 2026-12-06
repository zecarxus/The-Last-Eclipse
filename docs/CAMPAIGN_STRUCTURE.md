# The Last Eclipse — Campaign Structure

**Status:** Owner-approved direction, 2026-12-06. Narrative architecture is approved; most campaign areas and events are not yet implemented.
**Target players:** 2–6 in a private cooperative session.
**Target duration:** At least 2 hours for the main story route; approximately 2–6 hours depending on exploration, optional puzzles, dialogue and group pace.
**Platform priority:** Android first, with the Samsung Galaxy A04s as the minimum practical test target.

## 1. Campaign promise

The six mercenaries begin as friends trying to finish a contract. The story gradually turns their journey into an investigation of something that Edrath has concealed, misunderstood or forgotten. Their bond should be visible in small moments as well as major decisions.

The campaign should move through three emotional modes:
- **Belonging:** companionship, camp routines, shared food, jokes and practical teamwork.
- **Unease:** evidence that contradicts maps, records, memories and each other.
- **Pressure:** the group is discovered, pursued and forced to solve problems while deciding what evidence to protect and whom to trust.

The Presence remains unresolved. A ritual scene can show a being hidden by intense light without confirming what it is, what the ritual means or whether the participants understand what they are doing.

## 2. Player-count model

The target is 2–6 human players, not six mandatory simultaneous connections.

- With six players, all six protagonists can be controlled by human players.
- With two to five players, unselected protagonists should remain available as story companions or AI-controlled crew members.
- Critical puzzles must be completable with two active players. Additional players should make parallel tasks, observation and coordination easier, not become a hard requirement.
- The current repository has an initial ENet session/remote-transform foundation with a six-player cap. Full multiplayer character spawning, shared puzzle state, reconnect handling, save authority and voice chat are not implemented or validated.
- Do not claim the 2–6 player experience is ready until real multi-device sessions have been tested.

## 3. Campaign length target

The time target is a content-design goal, not a claim about the current prototype.

| Segment | Main-route target |
|---|---:|
| Forest reunion, barbecue and first clues | 20–30 minutes |
| Northern approach and first Edrath arrival | 15–25 minutes |
| Edrath investigation and faction encounters | 20–30 minutes |
| Trail toward the Presence and puzzle spaces | 20–30 minutes |
| Ritual discovery and pursuit | 20–35 minutes |
| Abandoned castle, final puzzles and ending | 25–40 minutes |
| **Main route target** | **About 2–3.5 hours** |

Optional exploration, side contracts, hidden rooms, alternate puzzle solutions, character conversations and additional faction evidence should extend a thorough playthrough toward 4–6 hours. Avoid stretching the campaign with empty walking or repeated filler tasks.

## 4. Story acts

### Act I — The Forest Reunion

**Purpose:** Make the six feel like a crew before the larger mystery takes over.

- The six land separately after the flying lighthouse emergency.
- The player searches the forest and finds the other five.
- The existing camp becomes a shared safe-feeling hub.
- Once everyone has returned, the group holds a small barbecue beside the campfire.
- During the meal, each character shares a different detail from their landing. Their accounts should contain small discrepancies, but no one immediately treats them as proof of anything supernatural.
- Players can inspect the crew's individual inventories and learn what practical tools each member brought.
- Every member visibly carries a Whisper-link communicator. It is a physical story prop; voice functionality is a later audio/multiplayer milestone.
- The group resumes the existing forest investigation: watchtower, caravan, monument, underground chamber and the uncharted-village lead.

The barbecue is a quiet, optional interaction after the last companion is found. It should not interrupt the player's control with a long unskippable cutscene.

### Act II — Edrath Is Alive

**Purpose:** Establish Edrath as a functioning kingdom rather than a ruined dungeon.

- The group reaches the northern gate and enters Edrath.
- Markets, workshops, homes, taverns, guards, public offices and religious/historical institutions are active.
- The crew tries to complete its original contract and locate the intended contact.
- Different factions offer incomplete, conflicting accounts of the forest route and the old records.
- Optional contracts and social scenes provide useful character moments and additional evidence.
- The group follows several clues toward a place or structure associated with the Presence.

### Act III — The Light Behind the Ritual

**Purpose:** Give the players a first direct but incomplete encounter with the mystery.

- The crew reaches a concealed site where a ritual is already underway.
- At its centre, the group glimpses a being obscured by powerful light. The shape, face and physical nature remain unreadable.
- The Researcher carries a fold-out plate camera and the players use it to take a photograph before the group is noticed.
- The ritual participants discover the intruders and pursue them. Their reason may be fear, secrecy, protection, fanaticism or something else; do not label every participant as a simple villain.
- The photograph is evidence, but it may be overexposed, incomplete or subtly different when reviewed later. Do not use this to invalidate player agency; give the players something concrete to discuss.

### Act IV — The Pursuit and the Castle

**Purpose:** Turn investigation into cooperative problem-solving under pressure.

- The crew must escape the ritual site and reach a route toward an abandoned castle within Edrath.
- Use original environmental puzzles inspired by the *style* of cooperative survival-adventure games: readable clues, mechanisms, timed coordination, observation, route planning and pressure.
- Do not copy exact puzzle layouts, story beats, characters, dialogue or assets from existing games.
- Puzzles should support two players, with additional players able to split tasks or compare observations.
- Character-specific items should create alternate solutions and useful advantages, not hard-lock the main route when a particular human player is absent.
- Pursuit sequences should be tense and legible on a phone. Failure should usually cost time, resources or route options rather than repeatedly forcing a full restart.

### Act V — The Last Gate

**Purpose:** End the first game with a consequential separation and a clear reason for a sequel.

- The abandoned castle becomes the final major playable space of the first campaign.
- The group discovers that leaving Edrath together may not be possible.
- At least one of the six is unable to leave Edrath by the end of the first game. The identity and exact circumstances should be driven by accumulated decisions, trust, evidence and puzzle outcomes—not a random selection.
- The ending should preserve meaningful agency: players should understand what choice or chain of events led to the separation, even if the deeper cause remains mysterious.
- The Last Eclipse 2 can continue from the perspective of those who leave, those who remain, or both.
- Do not reveal the true nature of the Presence merely to explain the cliffhanger.

## 5. Puzzle design principles

- Every puzzle communicates its rules through the environment before it demands a solution.
- Use multiple clue channels: shape, light, sound, text, movement and object placement.
- Make character inventory items useful in several different contexts.
- Allow a second route, hint or recovery path if a player lacks a specific tool.
- Avoid requiring voice chat; all essential communication must also work through in-game visual cues or text.
- Keep interaction targets and puzzle symbols readable at mobile scale.
- Puzzle states must eventually be authoritative and synchronised for co-op; current networking code does not yet provide that.

## 6. Ending and sequel continuity

The first game's ending should not be a simple victory screen. The crew may expose part of the ritual, preserve the photograph, lose access to the flying lighthouse, and become divided by the final events. The unresolved member(s) in Edrath become a central question for the sequel.

The sequel hook is approved at the story-direction level. Exact character identity, branching logic, save transfer and the opening of The Last Eclipse 2 remain undecided.

## 7. Implementation boundary

Current source additions for this direction:
- A six-profile starting-loadout registry.
- A read-only inventory viewer in the forest HUD.
- A visible low-poly communicator prop on the player and companion placeholders.
- A barbecue prop and an interaction that unlocks after all five separated companions return.

Not implemented:
- Actual item pickup, consumption, equipment slots, transfer, storage or save persistence.
- Working communicator or voice chat.
- Edrath city, ritual site, pursuit sequence, castle, puzzles or sequel ending.
- Fully playable 2–6 player co-op.
- A measured 2–6-hour playthrough.

All duration and later-act details remain targets until built and tested.


## 8. First field-evidence interaction — implementation update

The Researcher's fold-out plate camera now has its first prototype use in the forest: inspecting the underground chamber inscription records **Plate 01 — The Sixfold Inscription** in the crew's field evidence journal. The entry describes the six carved impressions and an oddly washed-out centre. Players can open the NOTES panel (or press J) after the first evidence item is recorded.

This is a scripted narrative record, not a real screenshot or image file. Evidence is currently held in runtime memory only; it is not saved across sessions or synchronised across network peers. The later Presence photograph should build on this system, not be confused with this first forest clue.
