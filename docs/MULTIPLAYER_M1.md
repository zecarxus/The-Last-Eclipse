# Multiplayer M1 — Session and crew roles

## Status
Implementation checkpoint on branch `multiplayer/m1-network-session-integration`.
This is source-level work and is **not yet validated in the Godot editor or on two Android devices**.

## Included
- ENet host/client session lifecycle remains compatible with the existing private-session panel.
- Crew role selection is exposed in the session panel.
- Each peer can hold at most one role at a time. Choosing a different available role replaces that peer's previous choice.
- A role can be held by only one peer. The host arbitrates simultaneous/conflicting claims; rejected claims are corrected by the authoritative role broadcast.
- Role assignments are cleared when a peer disconnects or the session ends.
- Late joiners receive the current role assignments.
- Role UI lists each crew role as available or shows the player currently holding it.
- Host transform replication accepts peer ID 1 on clients, fixing the earlier host-invisible condition.
- Client transform relays are sent to peers other than the originating sender.

## Not included / not claimed complete
- Character/avatar spawning and authoritative movement.
- NAT traversal, relay servers, matchmaking, invite codes or internet-wide connectivity guarantees.
- Voice or proximity chat.
- Persistent campaign save synchronization.
- Real-device multiplayer testing, packet-loss testing or abuse/load testing.

## Validation still required
1. Open the project in Godot 4.4.1 and run the project parser/import.
2. Host on one Android device and join from a second device on the same Wi-Fi.
3. Confirm both devices see both player transforms, including the host.
4. Have both peers attempt to claim the same role; exactly one should own it.
5. Confirm one peer cannot occupy two roles; changing to another free role replaces the previous assignment.
6. Disconnect a peer and confirm its role becomes available.
7. Repeat with up to six peers before calling this milestone stable.

## Owner rule
Crew roles are unique: **one role per player, and one player per role**. Role selection is optional until a player claims one; the session UI displays the unselected state.
