
extends Interactable

var is_open := false


func _ready() -> void:
	interaction_name = "Open Door"


func interact(_player: CharacterBody2D) -> void:
	is_open = not is_open

	if is_open:
		interaction_name = "Close Door"
	else:
		interaction_name = "Open Door"

