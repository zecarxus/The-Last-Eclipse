# Multiplayer Foundation — implementation status

## Current implementation

`scripts/network_session.gd` is registered as the `NetworkSession` autoload. It provides the first private-session lifecycle layer using Godot ENet high-level multiplayer transport.

- Host a session on a selected UDP port.
- Open a basic in-game panel from Pause with host/join/leave controls, player name, host address, port, status and roster display.
- Join by host address and port (direct address entry).
- Limit the host to five remote clients, six total players including the host.
- Register bounded display names and replicate the session roster.
- Handle peer join/leave, failed connection, host disconnect and explicit leave.
- Return the multiplayer API to an offline peer when a session closes.

## Explicit limitations

This is **not yet a complete multiplayer game**. The current forest still creates one locally controlled player per running instance; other peers appear as lightweight remote capsule proxies rather than full replicated character scenes. The host/join panel is a first LAN-oriented interface, not a finished lobby. Shared interaction authority, shared quest state, reconnection tokens, invite-code flow, relay service and internet matchmaking are not implemented.

The first connection test should use two devices on the same Wi-Fi network. Direct address joining may require router/firewall configuration across different networks; it is not an invite-code or relay solution.

## Next implementation steps

1. Validate the existing host/join, roster, chat and remote-proxy foundation on two devices on the same Wi-Fi.
2. Replace capsule proxies with the same character scene used by local players, with per-peer authority and ownership-safe input.
3. Move important interactions and shared quest/checkpoint state behind host authority.
4. Add reconnect-safe session handling and explicit connection timeout/error states.
5. Test two devices on LAN, then scale to six and exercise disconnect/rejoin cases.

A green headless import/smoke check does not prove network behaviour. Network acceptance requires multiple running game instances and, ultimately, physical Android devices.


## Remote player presence and movement — first implementation

The forest scene now creates a lightweight remote character proxy for each other peer in the current roster. The proxy displays the peer's current crew name and receives position/facing snapshots through the host. Clients send their own snapshots to the host; the host relays accepted snapshots to the other clients. Remote proxies interpolate toward the latest received position to reduce visible snapping.

This is intentionally a small first pass:
- The local player remains the normal locally controlled character.
- Remote proxies are visual placeholders, not full player-controller instances.
- Snapshot replication is host-relayed and currently sends position plus yaw only.
- No prediction, reconciliation, lag compensation, authoritative collision simulation, or anti-cheat movement validation is implemented.
- Shared interactions, companion discovery, clue state, checkpoint state, reconnect and host migration remain future work.
- LAN testing on two devices is still required; source presence and a passing headless import are not proof of working network play.

The next network milestone is to test two devices on the same Wi-Fi, correct any real runtime issues, then move shared interaction/checkpoint state behind host authority.


## Host visibility correction — 2026-12-07

A source-level defect was found in the client-side transform relay handler: it rejected every peer ID less than or equal to 1. In Godot ENet, peer ID 1 is the server/host, so clients discarded the host's position snapshots even though the host was publishing them. The guard now rejects only IDs below 1, allowing the valid host ID through while retaining finite position/yaw checks.

A repository validator assertion now protects this specific contract. This is a source fix, not proof of runtime networking. The next verification still requires Godot parser/headless validation followed by a two-device LAN session checking host and client visibility in both directions, roster updates, chat delivery and disconnect cleanup.
