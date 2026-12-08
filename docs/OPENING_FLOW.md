# Opening Flow — Private Crew to Flying Lighthouse

**Status:** First source implementation exists on `owner/opening-lobby-fpp-visual-reset`. It has not yet passed Godot parsing, runtime multiplayer or Android visual testing.

## Approved player flow

1. Start the app at the main menu.
2. Host creates a private crew session.
3. Other players join the host's session.
4. Lobby shows up to six player slots and each player's Ready state.
5. Every player must mark Ready.
6. Only the host sees the Play button; it stays disabled until all connected players are Ready.
7. Host starts the expedition; the start event is sent to all connected peers.
8. The game enters the flying-lighthouse opening flight from a black frame and fades into the scene.
9. The flight leads into the forest chapter after the emergency landing.

## Current source implementation

- Launch scene: `scenes/main_menu.tscn`.
- Main menu script: `scripts/main_menu.gd`.
- Lobby scene: `scenes/crew_lobby.tscn`.
- Lobby script: `scripts/crew_lobby.gd`.
- Session manager: `scripts/network_session.gd`.
- Opening flight target: `scenes/opening_flight_prototype.tscn`.
- FPP controller: `scripts/player_controller.gd`.
- Project launch setting: `project.godot`.

## Important multiplayer boundary

The current implementation uses direct ENet host addressing. It is suitable as an early same-network/LAN test path, not a polished internet invitation system. The local address displayed by the host may not be reachable from outside that Wi-Fi network. Internet multiplayer needs an explicit relay/dedicated-server or NAT traversal design, hosting/deployment, security and connection-loss handling.

## Acceptance checklist

- [ ] Main menu fits 16:9 landscape and common phone safe areas.
- [ ] Host can create a session and sees their own lobby slot.
- [ ] Two devices on the same Wi-Fi can join using the host address.
- [ ] Each player sees the same roster and ready-state changes.
- [ ] A player cannot start the game unless every connected player is Ready.
- [ ] Only the host has the Play control.
- [ ] Host launch moves all peers to the same opening flight scene.
- [ ] Host disconnect and client disconnect return to a clear, safe state.
- [ ] Six-player roster cap is enforced.
- [ ] Godot 4.4.1 parser/import succeeds.
- [ ] Android build installs and opens on Samsung Galaxy A04s.
- [ ] Opening fade is visually smooth and does not hide or delay input unexpectedly.

## First-person-only policy

Exploration is first-person only. There is no third-person toggle. Tune movement, camera height, look sensitivity and interaction reach for first-person play. Remote players and NPCs remain visible in the world and require complete authored models and animation.

## Not yet included

- Internet invite codes, relay, dedicated servers or NAT traversal.
- Steam/Google Play friend invites.
- Voice chat.
- Reconnect tokens, host migration or session persistence.
- Final cinematic cutscene, final lighthouse model, authored character assets or final audio.


## Flight camera update — first-person pilot viewpoint

The opening flight now creates a camera at the pilot position and parents it to the flying lighthouse, so the view follows vessel heading, pitch and roll. A subtle speed-linked FOV shift communicates acceleration. This is not visually accepted yet: check sightlines, deck/hull occlusion, camera comfort and mobile performance in Godot and on the target phone.
