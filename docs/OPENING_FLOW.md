# Opening Flow — Private Crew to Flying Lighthouse

**Implementation branch:** `owner/opening-lobby-fpp-visual-reset` (draft PR #10; not merged into `main`).  
**Automated validation:** GitHub Actions run #599 passed both jobs on the session-cleanup revision: repository/reference validation plus Godot 4.4.1 import, script parsing, gameplay-start check, and headless launches of the main scene, lighthouse preview, pilot station and opening-flight prototype. The flying-lighthouse visual refinement and its new regression assertions are newer changes; they require a fresh run before being called validated.  
**Manual acceptance:** Not yet complete. CI does not prove two-device multiplayer, visual quality, phone layout or Samsung A04s performance.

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

## Multiplayer boundary

The current implementation uses direct ENet host addressing. The host displays a local address for same-Wi-Fi/LAN testing. This is not an internet invite code and may not be reachable outside the host's network. Internet multiplayer needs an explicit relay/dedicated-server or NAT traversal design, hosting/deployment, security and connection-loss handling.

## Acceptance checklist

- [x] Main scene is configured to launch the private crew menu.
- [x] Host and join actions are connected to the session manager.
- [x] Lobby Ready state and host-only Play gate are connected to the session manager.
- [x] Godot 4.4.1 import and script parsing pass in CI.
- [x] CI headlessly launches the main scene and opening-flight prototype.
- [x] Clear transient Ready state and per-peer chat throttles when a session ends, a connection fails, or a peer disconnects.
- [x] Add repository assertions to prevent regression of the session-cleanup contract.
- [ ] Main menu fits 16:9 landscape and common phone safe areas when visually checked.
- [ ] Host can create a session and sees their own lobby slot on device.
- [ ] Two devices on the same Wi-Fi can join using the host address.
- [ ] Each player sees the same roster and ready-state changes in a live session.
- [ ] A player cannot start the game unless every connected player is Ready in a live session.
- [ ] Only the host has the Play control on device.
- [ ] Host launch moves all peers to the same opening flight scene in a live session.
- [ ] Host disconnect and client disconnect return to a clear, safe state in a live session.
- [ ] Six-player roster cap is verified in a live session.
- [ ] Android build installs and opens on Samsung Galaxy A04s.
- [ ] Opening fade is visually smooth and does not hide or delay input unexpectedly.
- [ ] Flying-lighthouse silhouette, rotor clearance, lantern framing and six glider silhouettes are visually reviewed from multiple angles.
- [ ] Pilot camera sightline is checked in a rendered frame; headless launch does not prove the view is unobstructed.
- [ ] Pilot controls and telemetry fit the Galaxy A04s landscape viewport without clipped or undersized touch targets.

## First-person-only policy

Exploration is first-person only. There is no third-person toggle. Tune movement, camera height, look sensitivity and interaction reach for first-person play. Remote players and NPCs remain visible in the world and require complete authored models and animation.

## Flying-lighthouse visual pass — 2026-12-08

The procedural vessel received a structural art pass: layered stone/iron collars, circular deck and lantern rails, lantern seals, tower buttresses, elevated rotor support arms, sculpted glider hull forms, raised bows and wing ribs. This improves the authored silhouette and material layering while keeping geometry procedural and relatively inexpensive. It is still not a final authored Blender model or a verified rendered result. The source-level regression validator now checks for these defining features.

The flight controller, forced fuel-shortage narrative, weather escalation, instrument anomaly, pilot camera and fade remain in place. No cinematic crew dialogue, emergency release/landing sequence, final character models, final soundscape or device-tested control layout is claimed complete.

## Not yet included

- Internet invite codes, relay, dedicated servers or NAT traversal.
- Steam/Google Play friend invites.
- Voice chat.
- Reconnect tokens, host migration or session persistence.
- Final cinematic cutscene, final lighthouse model, authored character assets or final audio.

## Flight camera

The opening flight creates a camera at the pilot position and parents it to the flying lighthouse, so the view follows vessel heading, pitch and roll. A subtle speed-linked FOV shift communicates acceleration. This has only passed a headless scene launch; sightlines, hull occlusion, camera comfort and mobile performance still need visual testing.
