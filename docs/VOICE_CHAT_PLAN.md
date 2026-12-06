# Voice Chat — Technical Evaluation Plan

**Status:** Not implemented. Text chat exists as an early host-relayed prototype. No voice provider or transport has been selected.

## Requirements for The Last Eclipse

- Android-first, with the Samsung Galaxy A04s as the first real-device target.
- Private parties of up to six players.
- Keep existing ENet movement/session traffic working; voice should be a separate subsystem.
- **Proximity voice is a core communication requirement for the forest experience**, not a distant optional extra. Players should naturally hear nearby companions more clearly; voices should attenuate with distance and become inaudible beyond a designed range.
- A party-wide / global voice mode may be offered later as an explicit toggle or special story mode, but it must not replace proximity as the default in-world behaviour.
- Push-to-talk as the initial default, with clear mute and microphone-permission controls.
- No microphone capture before the player explicitly enables voice and grants Android permission.
- No recording or storage of voice by default.
- Graceful fallback to text chat when voice is unavailable, denied or disconnected.
- Do not require HeyGen or another TTS service at runtime. HeyGen is for authored NPC dialogue assets, not live player voice chat.

## Current project baseline

- Godot 4.4.1, GDScript, Android export not yet configured.
- ENet host/join and transform snapshots exist in source, but real network tests have not been completed.
- Host-relayed text chat is now in source, but two-device delivery has not been tested.
- The project has no verified Android APK yet.

## Technical findings

### Godot microphone capture

Godot 4.4 provides `AudioStreamMicrophone`, which can play microphone input and be combined with `AudioEffectCapture` to process or save it. Microphone input must be enabled in project settings and the exported app must have the appropriate platform permission. This supplies capture primitives, not a complete voice-chat transport, codec, jitter buffer, echo cancellation or NAT traversal solution.

Reference: https://docs.godotengine.org/en/4.4/classes/class_audiostreammicrophone.html

### WebRTC in native Godot

Godot's WebRTC classes on native platforms require an external GDExtension; Android exports also need the Internet permission. WebRTC is designed for low-latency real-time communication and can attempt direct peer connections, but requires signaling and may need relay infrastructure when direct paths fail.

Reference: https://docs.godotengine.org/en/stable/tutorials/networking/webrtc.html

### LiveKit Godot extension candidate

A community Godot-LiveKit extension advertises voice tracks, audio capture and processing, Android builds and a LiveKit server integration. However, its repository currently declares Godot 4.5 as its target, while this game is on 4.4.1. The Asset Library listing also marks the extension unstable. Its README's platform list and the Asset Library's Android claims are not fully aligned. Therefore it is a **candidate for a disposable compatibility test, not an approved dependency**. Do not upgrade the game engine or add the extension to the main project until a separate test confirms Android ARM64 support, export requirements, microphone permission flow, runtime stability and licensing.

References:
- https://github.com/NodotProject/godot-livekit
- https://store.godotengine.org/asset/jake-cattrall/godot-livekit/

## Evaluation sequence

1. Finish a verified Android debug-export pipeline before choosing a native voice extension.
2. Confirm two-device ENet sessions and reconnect behaviour on real devices.
3. Build a separate test project for any candidate voice extension; do not destabilise the main project.
4. Verify Android ARM64 export, microphone permission prompt, headset/speaker routing, mute, push-to-talk, disconnect/reconnect, background/resume and low-end-device performance.
5. Compare total service cost, room limits, data handling, retention, privacy controls and whether self-hosting is practical.
6. Only then choose a provider and integrate it behind a small `VoiceChatService` abstraction.

## Initial architecture recommendation

- Keep ENet responsible for game state and the existing party/session roster.
- Keep voice in its own subsystem and room/channel, keyed to the same private party identity.
- Use the replicated player positions as inputs to a **server-authoritative proximity policy** or a trusted voice-provider spatial feature; do not trust arbitrary client-supplied distance claims.
- Apply smooth distance attenuation, a clear maximum hearing radius, and a short fade rather than abrupt cut-offs. Exact radius and curve are gameplay-tuning decisions to be tested in the forest.
- Preserve occlusion as a later refinement: terrain/buildings may dampen voices, but do not block speech until the basic distance model is reliable.
- Keep a deliberate global/party-wide override separate from the default proximity channel.
- Make mute state local and immediate; add a clear per-player mute indicator.
- If the voice service fails, gameplay and text chat must continue.
- Never send raw unbounded microphone buffers over the current transform RPC. Audio requires a proper media transport and codec strategy.

## Proximity voice design requirements

1. **Default mode:** proximity voice in the shared world. Nearby companions are audible; distant companions are not automatically heard just because they belong to the same party.
2. **Spatial behaviour:** use world-space player positions, a configurable maximum range, smooth attenuation and a short fade at the boundary. The listener should not hear their own transmitted voice.
3. **Party boundaries:** only members of the same private session can exchange voice. Proximity never exposes audio to other sessions.
4. **Controls:** local mute, per-player mute, push-to-talk option, microphone permission state and an obvious voice-enabled indicator. Muting must take effect locally immediately.
5. **Fallback:** text chat remains available if voice is disabled, denied, unsupported or disconnected.
6. **Mobile constraints:** test speaker/headphone routing, echo, background/resume, low-end Android performance and network loss on the Samsung Galaxy A04s.
7. **Future occlusion:** walls, dense structures and terrain can reduce audibility only after basic proximity attenuation works. Do not add costly per-frame raycasts for every player as the first implementation.
8. **Testing:** verify two players at close, medium and out-of-range distances, then test six-player load and reconnects. No final range is locked until tested against forest scale.

## Not done

- No microphone permission is enabled in the main project.
- No microphone capture code is present.
- No provider account, token service, room service or signaling server is configured.
- No voice chat UI, mute controls or push-to-talk controls exist.
- No audio has been transmitted between players.
