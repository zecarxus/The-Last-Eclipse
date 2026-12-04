# The New Eclipse

A private, six-player dark-fantasy co-op adventure for Android, built in stages.

## Technology direction

- **Engine:** Godot 4
- **Primary language:** GDScript
- **Platform target:** Android first
- **Networking:** Godot high-level multiplayer API, initially designed around private sessions of up to six players
- **Rust:** not part of the first prototype. It can be evaluated later for a specific performance-critical system if profiling proves it is needed.

This is a deliberate choice: Godot gives us an established 3D renderer, Android export path, scene tools, and multiplayer primitives. Rust would add integration and build complexity before we have a playable game. It does not automatically make graphics better or guarantee higher frame rates.

## Multiplayer communication

Planned features:

- **Session text chat:** reliable messages for the six players in the same game session.
- **Voice chat:** planned as an optional feature, subject to choosing and testing a suitable Android-compatible voice transport/service.
- **Voice controls:** push-to-talk, mute self, mute individual players, and a master voice-chat toggle.
- **Proximity voice:** a possible later enhancement; first make stable party voice work.

Text chat and voice will be separate systems from moment-to-moment movement updates, so chat traffic does not interfere with gameplay networking.

## World and visual direction

The opening begins aboard a literal flying lighthouse: a glowing lantern above, four windmill-like rotors, and gliding boats attached underneath. The six mercenaries escape when the vessel is lost over the forest near Edrath. The world should balance inhabited settlements and ordinary life with gothic architecture and uncanny mysteries surrounding the Presence.

The visual target is atmospheric, detailed, and scalable for mobile hardware. We will build a small polished vertical slice before expanding the world.

## Development milestones

1. Project foundation and mobile-friendly 3D test scene.
2. Character movement, camera, interaction, and environment prototype.
3. Multiplayer lobby and six-player session synchronization.
4. Session text chat and player communication UI.
5. Optional voice-chat prototype and Android device testing.
6. Forest opening vertical slice, then expand toward Edrath.

## Current status

Project initialized. The features above are goals, not claims that they are already implemented. Voice chat requires additional integration and real-device testing. No copyrighted music recordings are bundled; soundtrack cues remain placeholders until the required game-use permissions are secured.
