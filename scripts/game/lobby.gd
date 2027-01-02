extends CanvasLayer

const PORT := 7777
const MAX_CLIENTS := 3
const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const SPAWN_POINT := Vector2(447, 313)

@onready var players: Node2D = $"../Players"

var spawner := MultiplayerSpawner.new()
var menu: Control
var address: LineEdit
var status: Label


func _ready() -> void:
	layer = 10
	_build_menu()

	spawner.name = "PlayerSpawner"
	spawner.spawn_function = _create_player
	add_child(spawner)
	spawner.spawn_path = spawner.get_path_to(players)

	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(menu.hide)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func host() -> void:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT, MAX_CLIENTS) != OK:
		status.text = "Could not host. Is the port already in use?"
		return
	multiplayer.multiplayer_peer = peer
	menu.hide()
	_spawn(1)


func join() -> void:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_client(address.text.strip_edges(), PORT) != OK:
		status.text = "Invalid address."
		return
	multiplayer.multiplayer_peer = peer
	status.text = "Connecting..."


# Only the host spawns and removes players.
func _spawn(id: int) -> void:
	var offset := Vector2(players.get_child_count() * 24, 0)
	spawner.spawn({"id": id, "position": SPAWN_POINT - offset})


# Runs on every machine for each spawned player.
func _create_player(data: Dictionary) -> Node:
	var player := PLAYER_SCENE.instantiate()
	player.name = str(data.id)
	player.position = data.position
	return player


func _on_peer_connected(id: int) -> void:
	if multiplayer.is_server():
		_spawn(id)


func _on_peer_disconnected(id: int) -> void:
	if multiplayer.is_server() and players.has_node(str(id)):
		players.get_node(str(id)).queue_free()


func _on_connection_failed() -> void:
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	status.text = "Connection failed."


func _on_server_disconnected() -> void:
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	get_tree().reload_current_scene()


func _build_menu() -> void:
	menu = ColorRect.new()
	menu.color = Color(0.05, 0.05, 0.08)
	add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	menu.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 260
	center.add_child(box)

	var host_button := Button.new()
	host_button.text = "Host"
	host_button.pressed.connect(host)
	box.add_child(host_button)

	address = LineEdit.new()
	address.text = "127.0.0.1"
	box.add_child(address)

	var join_button := Button.new()
	join_button.text = "Join"
	join_button.pressed.connect(join)
	box.add_child(join_button)

	status = Label.new()
	box.add_child(status)