class_name Interactable
extends Area2D

@export var interaction_name: String = "Interact"

func interact(player: CharacterBody2D) -> void:
	var parent := get_parent()

	if parent.has_method("_interact"):
		parent._interact(player)

func get_interaction_text() -> String:
	return interaction_name
