extends Node2D

@onready var physics_shape: CollisionShape2D = \
	$StaticBody2D/CollisionShape2D

@onready var interaction_area: Interactable = \
	$InteractionArea

@onready var light_occluder: LightOccluder2D = \
	$LightOccluder2D

var is_open := false


func _ready() -> void:
	interaction_area.interaction_name = "Open Door"


func _interact(_player: CharacterBody2D) -> void:
	is_open = not is_open

	physics_shape.set_deferred("disabled", is_open)
	light_occluder.visible = not is_open

	interaction_area.interaction_name = (
		"Opened" if is_open else "Closed"
	)
