extends Node2D

@export var room_light: PointLight2D

@onready var interaction_area: Interactable = $InteractionArea


func _ready() -> void:
	room_light.enabled = false
	interaction_area.interaction_name = "Toggle Light"
	multiplayer.peer_connected.connect(_on_peer_connected)


func _interact(_player: CharacterBody2D) -> void:
	_request_toggle.rpc_id(1)


@rpc("any_peer", "call_local", "reliable")
func _request_toggle() -> void:
	if multiplayer.is_server():
		_set_light.rpc(not room_light.enabled)


@rpc("authority", "call_local", "reliable")
func _set_light(on: bool) -> void:
	room_light.enabled = on


func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		_set_light.rpc_id(id, room_light.enabled)