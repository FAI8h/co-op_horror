class_name Equipment
extends Node2D

@export var display_name: String = "Equipment"
@export var hold_distance: float = 26.0

@onready var interaction_area: Interactable = $InteractionArea

var holder: CharacterBody2D = null
var is_on := false


func _ready() -> void:
	interaction_area.interaction_name = "Pick up " + display_name
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)


# --- Requests: any player asks the host ---

func _interact(_player: CharacterBody2D) -> void:
	_request_pick_up.rpc_id(1)


func request_drop() -> void:
	_request_drop.rpc_id(1)


func request_use() -> void:
	_request_use.rpc_id(1)


@rpc("any_peer", "call_local", "reliable")
func _request_pick_up() -> void:
	if not multiplayer.is_server() or holder != null:
		return
	var id := multiplayer.get_remote_sender_id()
	var player := _find_player(id)
	if player == null:
		return
	# One item at a time: drop the current one first.
	if player.held_item != null:
		player.held_item._host_drop()
	_apply_state.rpc(id, global_position, is_on)


@rpc("any_peer", "call_local", "reliable")
func _request_drop() -> void:
	if multiplayer.is_server() and _sender_is_holder():
		_host_drop()


@rpc("any_peer", "call_local", "reliable")
func _request_use() -> void:
	if multiplayer.is_server() and _sender_is_holder():
		_apply_state.rpc(holder.name.to_int(), global_position, not is_on)


# --- Host side ---

func _host_drop() -> void:
	_apply_state.rpc(0, holder.global_position, is_on)


func _sender_is_holder() -> bool:
	return holder != null and holder.name == str(multiplayer.get_remote_sender_id())


func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		# Deferred so the players are spawned on the new machine first.
		_send_state_to.call_deferred(id)


func _send_state_to(id: int) -> void:
	var holder_id := holder.name.to_int() if holder != null else 0
	_apply_state.rpc_id(id, holder_id, global_position, is_on)


func _on_peer_disconnected(id: int) -> void:
	if multiplayer.is_server() and holder != null and holder.name == str(id):
		_host_drop()


# --- Runs on every machine ---

@rpc("authority", "call_local", "reliable")
func _apply_state(holder_id: int, at: Vector2, on: bool) -> void:
	if holder != null:
		holder.held_item = null

	holder = _find_player(holder_id)
	if holder != null:
		holder.held_item = self
		_follow_holder()
	else:
		global_position = at

	interaction_area.set_deferred("monitorable", holder == null)

	if on != is_on:
		is_on = on
		_on_toggled()


func _find_player(id: int) -> CharacterBody2D:
	for player in get_tree().get_nodes_in_group("players"):
		if player.name == str(id):
			return player
	return null


# Override in each tool.
func _on_toggled() -> void:
	pass


func _physics_process(_delta: float) -> void:
	if holder != null:
		_follow_holder()


func _follow_holder() -> void:
	global_position = holder.global_position + holder.facing_direction * hold_distance
