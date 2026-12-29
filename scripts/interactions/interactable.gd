class_name Interactable
extends Area2D

@export var interaction_name: String = "Interact"

signal interaction_available
signal interaction_unavailable


func interact(_player: CharacterBody2D) -> void:
	pass


func get_interaction_text() -> String:
	return interaction_name
