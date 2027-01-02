extends Node

@onready var sky : CanvasModulate = $Sky

var is_day : bool = false

func _ready() -> void:
	_set_night()
	multiplayer.peer_connected.connect(_on_peer_connected)


func _on_button_pressed() -> void:
	_request_toggle_sky.rpc_id(1)


func _set_day() -> void:
	sky.color = Color.WHITE
	


func _set_night() -> void:
	sky.color = Color.BLACK

@rpc("any_peer", "call_local", "reliable")
func _request_toggle_sky() -> void:
	if multiplayer.is_server():
		_set_sky.rpc(not is_day)

@rpc("authority", "call_local", "reliable")
func _set_sky(day : bool) -> void:
	is_day = day
	if is_day:
		_set_day()
	else:
		_set_night()
	

func _on_peer_connected(id : int) -> void:
	if multiplayer.is_server():
		_set_sky.rpc_id(id, is_day)
