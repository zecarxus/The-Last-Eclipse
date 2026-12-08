extends Node
## Private ENet session lifecycle for The Last Eclipse.
## Membership only: player spawning and transform replication are separate milestones.

signal session_state_changed(state: String, detail: String)
signal roster_changed(players: Dictionary)
signal peer_joined(peer_id: int, player_name: String)
signal peer_left(peer_id: int, player_name: String)
signal transform_received(peer_id: int, world_position: Vector3, yaw: float)
signal chat_message_received(peer_id: int, player_name: String, message: String)
signal lobby_changed(players: Dictionary)
signal game_start_requested

const MAX_PLAYERS: int = 6
const DEFAULT_PORT: int = 24560
const MIN_PORT: int = 1024
const MAX_PORT: int = 65535

enum SessionState { OFFLINE, HOSTING, CONNECTING, CLIENT }

var state: SessionState = SessionState.OFFLINE
var local_player_name: String = "Player"
var players: Dictionary = {}
var ready_players: Dictionary = {}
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
	ready_players.clear()
	_chat_last_sent_msec.clear()
	players[1] = local_player_name
	ready_players[1] = false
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
	ready_players.clear()
	_chat_last_sent_msec.clear()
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
	ready_players.clear()
	_chat_last_sent_msec.clear()
	state = SessionState.OFFLINE
	roster_changed.emit(players.duplicate(true))
	_emit_state("offline", "You left the session.")

func is_host() -> bool:
	return state == SessionState.HOSTING and multiplayer.is_server()

func get_player_count() -> int:
	return players.size()


func set_local_ready(value: bool) -> void:
	if state == SessionState.HOSTING:
		ready_players[1] = value
		_broadcast_lobby()
	elif state == SessionState.CLIENT:
		_submit_ready.rpc_id(1, value)

func everyone_ready() -> bool:
	if players.is_empty():
		return false
	for peer_variant in players.keys():
		if not bool(ready_players.get(int(peer_variant), false)):
			return false
	return true

func request_start_game() -> bool:
	if not is_host() or not everyone_ready():
		return false
	_start_game.rpc()
	game_start_requested.emit()
	return true

@rpc("any_peer", "call_remote", "reliable")
func _submit_ready(value: bool) -> void:
	if not is_host():
		return
	var sender_id := multiplayer.get_remote_sender_id()
	if sender_id <= 1 or not players.has(sender_id):
		return
	ready_players[sender_id] = value
	_broadcast_lobby()

@rpc("authority", "call_remote", "reliable")
func _receive_lobby(ready_state: Dictionary) -> void:
	if ready_state.size() > MAX_PLAYERS:
		return
	ready_players = ready_state.duplicate(true)
	lobby_changed.emit(players.duplicate(true))

@rpc("authority", "call_remote", "reliable")
func _start_game() -> void:
	if state != SessionState.CLIENT:
		return
	game_start_requested.emit()

func _broadcast_lobby() -> void:
	lobby_changed.emit(players.duplicate(true))
	_receive_lobby.rpc(ready_players)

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
	if not world_position.is_finite() or not is_finite(yaw):
		return
	transform_received.emit(sender_id, world_position, yaw)
	_relay_player_transform.rpc(sender_id, world_position, yaw)

@rpc("authority", "call_remote", "unreliable")
func _relay_player_transform(peer_id: int, world_position: Vector3, yaw: float) -> void:
	if peer_id <= 1 or not world_position.is_finite() or not is_finite(yaw):
		return
	transform_received.emit(peer_id, world_position, yaw)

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
	ready_players[peer_id] = false
	_broadcast_roster()
	peer_joined.emit(peer_id, "Joining...")

func _on_peer_disconnected(peer_id: int) -> void:
	var old_name := str(players.get(peer_id, "Player"))
	players.erase(peer_id)
	ready_players.erase(peer_id)
	_chat_last_sent_msec.erase(peer_id)
	if is_host():
		_broadcast_roster()
		_broadcast_lobby()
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
	ready_players.clear()
	_chat_last_sent_msec.clear()
	state = SessionState.OFFLINE
	roster_changed.emit(players.duplicate(true))
	lobby_changed.emit(players.duplicate(true))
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
	ready_players[sender_id] = false
	_broadcast_roster()
	_broadcast_lobby()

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
