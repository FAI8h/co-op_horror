extends Node2D

@onready var physics_shape: CollisionShape2D = $StaticBody2D/CollisionShape2D
@onready var interaction_area: Interactable = $InteractionArea
@onready var light_occluder: LightOccluder2D = $LightOccluder2D

var is_open := false


func _ready() -> void:
	_set_open(false)
	multiplayer.peer_connected.connect(_on_peer_connected)


func _interact(_player: CharacterBody2D) -> void:
	# Ask the host. It decides and tells everyone.
	_request_toggle.rpc_id(1)


@rpc("any_peer", "call_local", "reliable")
func _request_toggle() -> void:
	if multiplayer.is_server():
		_set_open.rpc(not is_open)


@rpc("authority", "call_local", "reliable")
func _set_open(open: bool) -> void:
	is_open = open
	physics_shape.set_deferred("disabled", open)
	light_occluder.visible = not open
	interaction_area.interaction_name = "Close Door" if open else "Open Door"


# Bring a late joiner up to date.
func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		_set_open.rpc_id(id, is_open)