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

This is **not yet a complete multiplayer game**. The current forest still creates one local player. No remote character scene, player spawning, movement replication, authority-checked interaction, shared quest state, reconnection token, invite-code flow, relay service or internet matchmaking is implemented. The current host/join panel is a first LAN-oriented interface, not a finished lobby.

The first connection test should use two devices on the same Wi-Fi network. Direct address joining may require router/firewall configuration across different networks; it is not an invite-code or relay solution.

## Next implementation steps

1. Add a small host/join lobby interface and expose connection status.
2. Spawn one player per connected peer with stable multiplayer authority.
3. Replicate remote movement and facing at a controlled update rate.
4. Make important interactions host-authoritative and synchronize shared progress.
5. Test two devices on LAN, then scale to six and exercise disconnect cases.

A green headless import/smoke check does not prove network behaviour. Network acceptance requires multiple running game instances and, ultimately, physical Android devices.
