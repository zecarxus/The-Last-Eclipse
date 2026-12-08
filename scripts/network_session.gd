extends Node
## Private ENet session lifecycle for The Last Eclipse.
## Membership only: player spawning and transform replication are separate milestones.

signal session_state_changed(state: String, detail: String)
signal roster_changed(players: Dictionary)
signal peer_joined(peer_id: int, player_name: String)
signal peer_left(peer_id: int, player_name: String)
signal transform_received(peer_id: int, world_position: Vector3, yaw: float)
signal chat_message_received(peer_id: int, player_name: String, message: String)
signal roles_changed(roles: Dictionary)

const CREW_SCRIPT = preload("res://scripts/crew_loadouts.gd")

const MAX_PLAYERS: int = 6
const DEFAULT_PORT: int = 24560
const MIN_PORT: int = 1024
const MAX_PORT: int = 65535

enum SessionState { OFFLINE, HOSTING, CONNECTING, CLIENT }

var state: SessionState = SessionState.OFFLINE
var local_player_name: String = "Player"
var players: Dictionary = {}
var player_roles: Dictionary = {}
var _enet_peer: ENetMultiplayerPeer
var _chat_last_sent_msec: Dictionary = {}

func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func create_host(port: int = DEFAULT_PORT, player_name: String = "Host") -> Error:
	if state != SessionState.OFFLINE:
		return ERR_ALREADY_IN_USE
	if not _is_valid_port(port):
		return ERR_INVALID_PARAMETER
	local_player_name = _clean_player_name(player_name, "Host")
	var candidate := ENetMultiplayerPeer.new()
	var result := candidate.create_server(port, MAX_PLAYERS - 1)
	if result != OK:
		_emit_state("offline", "Could not start host (error %d)." % result)
		return result
	_enet_peer = candidate
	multiplayer.multiplayer_peer = _enet_peer
	state = SessionState.HOSTING
	players.clear()
	player_roles.clear()
	players[1] = local_player_name
	roster_changed.emit(players.duplicate(true))
	_emit_state("hosting", "Private session open on port %d. Waiting for players." % port)
	return OK

func join_session(address: String, port: int = DEFAULT_PORT, player_name: String = "Player") -> Error:
	if state != SessionState.OFFLINE:
		return ERR_ALREADY_IN_USE
	if not _is_valid_port(port) or address.strip_edges().is_empty():
		return ERR_INVALID_PARAMETER
	local_player_name = _clean_player_name(player_name, "Player")
	var candidate := ENetMultiplayerPeer.new()
	var result := candidate.create_client(address.strip_edges(), port)
	if result != OK:
		_emit_state("offline", "Could not start connection (error %d)." % result)
		return result
	_enet_peer = candidate
	multiplayer.multiplayer_peer = _enet_peer
	state = SessionState.CONNECTING
	players.clear()
	player_roles.clear()
	_emit_state("connecting", "Connecting to %s:%d..." % [address.strip_edges(), port])
	return OK

func leave_session() -> void:
	if state == SessionState.OFFLINE:
		return
	if _enet_peer:
		_enet_peer.close()
		_enet_peer = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	players.clear()
	player_roles.clear()
	roles_changed.emit(player_roles.duplicate(true))
	state = SessionState.OFFLINE
	roster_changed.emit(players.duplicate(true))
	_emit_state("offline", "You left the session.")

func is_host() -> bool:
	return state == SessionState.HOSTING and multiplayer.is_server()

func get_player_count() -> int:
	return players.size()

func send_player_transform(world_position: Vector3, yaw: float) -> void:
	if state == SessionState.HOSTING:
		transform_received.emit(1, world_position, yaw)
		_relay_player_transform.rpc(1, world_position, yaw)
	elif state == SessionState.CLIENT:
		_submit_player_transform.rpc_id(1, world_position, yaw)

@rpc("any_peer", "call_remote", "unreliable")
func _submit_player_transform(world_position: Vector3, yaw: float) -> void:
	if not is_host():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if sender_id <= 1 or not players.has(sender_id):
		return
	if not _is_plausible_transform(world_position, yaw):
		return
	transform_received.emit(sender_id, world_position, yaw)
	# Relay to every peer except the sender; clients do not need their own echo.
	for other_id in multiplayer.get_peers():
		if other_id != sender_id:
			_relay_player_transform.rpc_id(other_id, sender_id, world_position, yaw)

@rpc("authority", "call_remote", "unreliable")
func _relay_player_transform(peer_id: int, world_position: Vector3, yaw: float) -> void:
	# Peer 1 is the host. Its transform must be accepted by clients.
	if multiplayer.get_remote_sender_id() != 1:
		return
	if peer_id < 1 or peer_id == multiplayer.get_unique_id():
		return
	if not _is_plausible_transform(world_position, yaw):
		return
	transform_received.emit(peer_id, world_position, yaw)


func _is_plausible_transform(world_position: Vector3, yaw: float) -> bool:
	if not world_position.is_finite() or not is_finite(yaw):
		return false
	if absf(world_position.x) > 2000.0 or absf(world_position.z) > 2000.0:
		return false
	return absf(world_position.y) <= 600.0

func claim_role(role_id: String) -> bool:
	if state != SessionState.HOSTING and state != SessionState.CLIENT:
		return false
	var wanted := role_id.strip_edges()
	if not wanted.is_empty() and not _valid_role_ids().has(wanted):
		return false
	if state == SessionState.HOSTING:
		_apply_role_claim(1, wanted)
	else:
		_request_role_claim.rpc_id(1, wanted)
	return true


func get_role_of(peer_id: int) -> String:
	return str(player_roles.get(peer_id, ""))


func is_role_taken(role_id: String) -> bool:
	for peer_id in player_roles:
		if str(player_roles[peer_id]) == role_id:
			return true
	return false


func _valid_role_ids() -> Array[String]:
	var ids: Array[String] = []
	for profile in CREW_SCRIPT.CREW:
		var data: Dictionary = profile
		ids.append(str(data.get("id", "")))
	return ids


@rpc("any_peer", "call_remote", "reliable")
func _request_role_claim(role_id: String) -> void:
	if not is_host():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if sender_id <= 1 or not players.has(sender_id):
		return
	_apply_role_claim(sender_id, role_id.strip_edges())


func _apply_role_claim(peer_id: int, role_id: String) -> void:
	# One role per player, and one player per role. A player's new choice
	# replaces their previous role; unavailable roles leave their choice intact.
	if role_id.is_empty():
		player_roles.erase(peer_id)
	elif _valid_role_ids().has(role_id):
		var taken_by_other := false
		for other_id in player_roles:
			if int(other_id) != peer_id and str(player_roles[other_id]) == role_id:
				taken_by_other = true
				break
		if not taken_by_other:
			player_roles[peer_id] = role_id
	_broadcast_roles()


func _broadcast_roles() -> void:
	roles_changed.emit(player_roles.duplicate(true))
	_receive_roles.rpc(player_roles)


@rpc("authority", "call_remote", "reliable")
func _receive_roles(roles: Dictionary) -> void:
	if roles.size() > MAX_PLAYERS:
		return
	var valid_ids := _valid_role_ids()
	var cleaned: Dictionary = {}
	var used_roles: Dictionary = {}
	for peer_id in roles:
		var role_id := str(roles[peer_id])
		if valid_ids.has(role_id) and not used_roles.has(role_id):
			cleaned[int(peer_id)] = role_id
			used_roles[role_id] = true
	player_roles = cleaned
	roles_changed.emit(player_roles.duplicate(true))


func send_chat_message(message: String) -> bool:
	var cleaned := _clean_chat_message(message)
	if cleaned.is_empty() or state == SessionState.OFFLINE or state == SessionState.CONNECTING:
		return false
	if state == SessionState.HOSTING:
		_accept_chat_message(1, cleaned)
	elif state == SessionState.CLIENT:
		_submit_chat_message.rpc_id(1, cleaned)
	else:
		return false
	return true


@rpc("any_peer", "call_remote", "reliable")
func _submit_chat_message(message: String) -> void:
	if not is_host():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if sender_id <= 1 or not players.has(sender_id):
		return
	var now := Time.get_ticks_msec()
	var previous := int(_chat_last_sent_msec.get(sender_id, 0))
	if now - previous < 800:
		return
	_chat_last_sent_msec[sender_id] = now
	var cleaned := _clean_chat_message(message)
	if cleaned.is_empty():
		return
	_accept_chat_message(sender_id, cleaned)


func _accept_chat_message(peer_id: int, message: String) -> void:
	var sender_name := str(players.get(peer_id, "Player"))
	chat_message_received.emit(peer_id, sender_name, message)
	if is_host():
		_receive_chat_message.rpc(peer_id, sender_name, message)


@rpc("authority", "call_remote", "reliable")
func _receive_chat_message(peer_id: int, sender_name: String, message: String) -> void:
	if peer_id < 1 or sender_name.is_empty():
		return
	var cleaned := _clean_chat_message(message)
	if cleaned.is_empty():
		return
	chat_message_received.emit(peer_id, sender_name.substr(0, 20), cleaned)


func _clean_chat_message(message: String) -> String:
	var cleaned := message.strip_edges().replace("\n", " ").replace("\r", " ")
	if cleaned.length() > 180:
		cleaned = cleaned.substr(0, 180)
	return cleaned


func _is_valid_port(port: int) -> bool:
	return port >= MIN_PORT and port <= MAX_PORT

func _clean_player_name(value: String, fallback: String) -> String:
	var cleaned := value.strip_edges()
	if cleaned.is_empty():
		cleaned = fallback
	return cleaned.substr(0, 20)

func _on_peer_connected(peer_id: int) -> void:
	if not is_host():
		return
	players[peer_id] = "Joining..."
	_broadcast_roster()
	peer_joined.emit(peer_id, "Joining...")

func _on_peer_disconnected(peer_id: int) -> void:
	var old_name := str(players.get(peer_id, "Player"))
	players.erase(peer_id)
	var role_was_removed := player_roles.erase(peer_id)
	if is_host():
		_broadcast_roster()
		if role_was_removed:
			_broadcast_roles()
	peer_left.emit(peer_id, old_name)
	roster_changed.emit(players.duplicate(true))

func _on_connected_to_server() -> void:
	state = SessionState.CLIENT
	_emit_state("connected", "Connected. Registering your player name...")
	request_join.rpc_id(1, local_player_name)

func _on_connection_failed() -> void:
	_reset_after_connection_error("Connection failed. Check the host address and network.")

func _on_server_disconnected() -> void:
	_reset_after_connection_error("The host disconnected. The session has ended.")

func _reset_after_connection_error(message: String) -> void:
	if _enet_peer:
		_enet_peer.close()
		_enet_peer = null
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	players.clear()
	player_roles.clear()
	roles_changed.emit(player_roles.duplicate(true))
	state = SessionState.OFFLINE
	roster_changed.emit(players.duplicate(true))
	_emit_state("offline", message)

func _broadcast_roster() -> void:
	roster_changed.emit(players.duplicate(true))
	_receive_roster.rpc(players)

@rpc("any_peer", "call_remote", "reliable")
func request_join(player_name: String) -> void:
	if not is_host():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if sender_id <= 1 or not multiplayer.get_peers().has(sender_id):
		return
	if not players.has(sender_id) or players.size() > MAX_PLAYERS:
		return
	players[sender_id] = _clean_player_name(player_name, "Player")
	_broadcast_roster()
	_receive_roles.rpc_id(sender_id, player_roles)

@rpc("authority", "call_remote", "reliable")
func _receive_roster(roster: Dictionary) -> void:
	if roster.size() > MAX_PLAYERS:
		return
	players = roster.duplicate(true)
	roster_changed.emit(players.duplicate(true))
	if state == SessionState.CLIENT:
		_emit_state("connected", "In session with %d/%d players." % [players.size(), MAX_PLAYERS])

func _emit_state(state_name: String, detail: String) -> void:
	session_state_changed.emit(state_name, detail)
