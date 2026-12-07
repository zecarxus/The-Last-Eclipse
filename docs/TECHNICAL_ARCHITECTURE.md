# The New Eclipse — Technical Architecture

**Status:** Initial architecture proposal; validate through prototypes and device testing.  
**Current engine direction:** Godot 4  
**Primary language:** GDScript  
**Initial target:** Android  
**Initial party size target:** Six players in private sessions

## 1. Architecture principles

1. Prefer the simplest architecture that can be tested early.
2. Separate gameplay state from chat and voice transport.
3. Keep authoritative game state explicit.
4. Do not add a backend service until a prototype demonstrates the need.
5. Profile on actual target devices before optimising based on assumptions.
6. Treat privacy, reconnection and failure handling as core requirements.
7. Document what has actually been tested.

## 2. Engine and language

Godot 4 with GDScript is the initial choice because it provides a 3D scene system, mobile export workflow, UI tools and high-level multiplayer APIs in one engine.

Rust is not part of the first prototype. Consider a lower-level component only when profiling identifies a specific bottleneck and a clear integration boundary. A different language does not automatically improve rendering or frame rate.

## 3. Rendering strategy

The repository currently uses the Compatibility renderer as a conservative starting point. This is not a final quality decision.

Before selecting production settings:
- Identify the minimum Android devices to support.
- Test Compatibility and Mobile renderer options on those devices.
- Measure frame time, memory use, thermal behaviour and battery drain.
- Establish scalable quality settings for shadows, effects, view distance and resolution.
- Prefer stable frame pacing over expensive visual effects.

The desired art direction is atmospheric and detailed. Achieve it through composition, lighting discipline, materials, silhouettes, animation and sound rather than relying only on high polygon counts.

## 4. Proposed project layout

```text
res://
  assets/
    audio/
    characters/
    environment/
    materials/
    ui/
  docs/
  scenes/
    main.tscn
    world/
    characters/
    ui/
  scripts/
    core/
    player/
    world/
    interaction/
    networking/
    chat/
  tests/
  addons/
```

Do not add empty folders merely for appearance; create them when their first real asset or script is added.

## 5. Scene and gameplay boundaries

Suggested future scene responsibilities:
- Main/bootstrap: load configuration and enter the selected game flow.
- World scene: environment, navigation and world objects.
- Player scene: movement, camera and player presentation.
- Interactable scene/script: common interaction contract for clues, doors and objects. The forest prototype uses `scripts/interactable.gd` and an `interactables` group for discovery.
- UI scenes: menus, HUD, chat and settings.
- Network session manager: connection lifecycle, host state and player roster.

Keep scene responsibilities small. Avoid one enormous script controlling every subsystem.

## 6. Networking proposal

Initial candidate: Godot high-level multiplayer API with a host-authoritative session model. This is a proposal, not a final commitment; test host migration needs, latency and reliability before expanding.

### State categories
- **Authoritative shared state:** quest flags, world changes, NPC state, shared inventory if introduced, checkpoint progress.
- **Replicated transient state:** player transforms, animation state and short-lived interaction signals.
- **Local-only state:** graphics settings, input preferences, audio levels and UI layout.
- **Player identity/profile:** only the minimum identifier needed for a private session.

### Reliability principles
- Validate important actions on the authority.
- Do not trust a client to award quest completion or modify shared persistent state without validation.
- Use appropriate update rates for movement rather than sending every frame as reliable traffic.
- Handle disconnects, reconnect attempts, host departure and session closure explicitly.
- Test poor connections and interrupted sessions.
- Keep session membership private and invite-based in the first release.

### Save model
Separate shared campaign progress from per-player preferences. A checkpoint should record enough state to restore the group consistently. Decide later whether the host device or a small dedicated backend owns persistent saves; do not silently assume a phone can safely host a permanent world.

## 7. Text chat

Text chat is a session feature, not part of movement replication.

Initial requirements:
- Private session scope.
- Bounded message length and rate.
- Basic input validation.
- Mute/block controls.
- No unnecessary storage of message history.
- Clear feedback when messages cannot be sent.
- Avoid collecting personal information in chat metadata.

## 8. Voice chat

Voice is optional and should be integrated only after core multiplayer is stable.

Evaluation checklist for any provider or transport:
- Android support and Godot integration path.
- Six-player party reliability.
- Latency and bandwidth behaviour.
- Push-to-talk support.
- Mute-self and mute-individual controls.
- Master voice toggle.
- Privacy policy, data handling and age suitability.
- Pricing, free-tier limits and future scaling costs.
- Recovery after network interruption.

Start with party voice. Proximity voice requires additional spatial routing and testing and is deferred.

Do not implement voice by streaming raw audio through ordinary gameplay RPCs. Use a purpose-built voice transport/service if selected.

## 9. Mobile controls

The owner has approved a controller-inspired landscape touch layout, similar in logic to Xbox/cloud-gaming overlays. The current twin-stick HUD is a temporary proof of concept and should be replaced in the next input milestone.

Required layout:
- Left virtual movement stick.
- Right-side camera-look region with independent swipe handling.
- Large A/B/X/Y face-button cluster for contextual actions.
- Suggested initial mapping: A interact, B back/cancel, X inventory/crew pack, Y journal/field notes. Keep bindings configurable as gameplay evolves.
- Shoulder/trigger-style controls only when a real gameplay action requires them; avoid crowding the screen with unused buttons.
- Pause/settings separated from movement and action hit regions.
- Landscape aspect-ratio adaptation, adjustable sensitivity and later HUD scale/opacity/handedness settings.
- Physical gamepad support where Android/Godot permit it; touch remains a complete primary input method.

Input layers must not steal each other's touches: pressing A/B/X/Y must not rotate the camera, and camera look must not activate a nearby action button. Keep large targets and avoid requiring excessive simultaneous finger holds.

## 10. Performance and quality

Measure:
- Average and worst-case frame time.
- Memory use and scene loading.
- Thermal throttling during longer sessions.
- Network bandwidth per player.
- Reconnection time.
- Battery impact.

Optimisation candidates include level-of-detail, visibility ranges, baked or simplified lighting where appropriate, object pooling when profiling supports it, texture budgets and limiting expensive transparent effects.

## 11. Security and privacy baseline

- Private invite-only sessions initially.
- Do not embed service secrets or API keys in the client.
- Keep credentials and server secrets out of Git.
- Validate client-originated state changes.
- Collect the minimum personal data required.
- Make voice optional and provide mute controls.
- Do not store chat or voice recordings by default.
- Document any third-party service and its data handling before integration.

## 12. Build and test strategy

Every milestone should state:
- What changed.
- How to run it.
- What is expected to happen.
- What has been tested and on which device/runtime.
- Known limitations.
- Next acceptance criteria.

A file committed to GitHub is not proof that the project imports, runs, exports or performs correctly. Runtime and Android testing must be reported separately from code review.

## 13. Current technical status

### Implemented in source (runtime unverified)

The feature branch `prototype/forest-slice-polish` currently contains:
- A procedural forest blockout with a watchtower landmark, simple tree-trunk collision and low-amplitude wind response on tree visuals.
- Subtle movement camera bob driven by grounded horizontal player speed.
- Loose caravan cargo crates use damped rigid-body physics; the player applies a small time-scaled impulse on contact.
- A third-person player with keyboard movement and camera look, plus a separate procedural humanoid placeholder that turns toward movement and uses a simple speed-driven arm/leg cycle (runtime unverified).
- A touchscreen virtual joystick, right-side camera drag and an INSPECT button.
- A reusable interactable script and two inspectable story clues.
- A gated objective sequence: inspect both clues to unlock the Old Watchtower map case; inspect the map to reveal a sealed stairwell; inspect the entrance to enter the underground chamber; inspect the lighthouse monument to unlock the return route.
- A simple inspected-state visual on clue markers (question mark becomes a green check).
- A manual verification checklist in `docs/FOREST_TESTING_CHECKLIST.md`.

The prototype is still a bootstrap implementation: `scripts/main.gd` creates the environment, player and HUD procedurally. The player presentation is now separated into `scripts/player_presentation.gd`, while movement remains in `scripts/player_controller.gd`. Split more systems into authored scenes when the current slice has passed runtime validation; avoid a premature architecture rewrite.

### Not yet verified

GitHub Actions has passed a headless Godot 4.4.1 editor import/script-parse step and a brief main-scene launch. Visual behaviour in the editor, Android export, touch behaviour on a physical device and performance have not been tested. These acceptance checks remain pending. A CI smoke test is not a substitute for running the project on the target phone.

### Not yet implemented

A first ENet session lifecycle and six-player roster foundation now exist in `scripts/network_session.gd`; the lobby UI, remote player spawning, movement replication, shared persistent state, text chat, voice, the flying-lighthouse opening sequence and the Edrath hub remain future milestones. Do not describe them as implemented until code and acceptance tests exist.
