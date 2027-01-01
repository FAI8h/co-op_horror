extends Node2D

@export var room_light: PointLight2D

@onready var interaction_area: Interactable = $InteractionArea

func _ready() -> void:
	room_light.enabled = false
	interaction_area.interaction_name = "Toggle Light"

func _interact(_player: CharacterBody2D) -> void:
	room_light.enabled = not room_light.enabled
