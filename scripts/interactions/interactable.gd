class_name Interactable
extends Area2D

@export var interaction_name: String = "Interact"

signal interaction_available
signal interaction_unavailable



func get_interaction_text() -> String:
	return interaction_name

func interact(player: CharacterBody2D) -> void:
	var parent := get_parent()

	if parent.has_method("_interact"):
		parent._interact(player)