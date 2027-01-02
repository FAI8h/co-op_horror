class_name Equipment
extends Node2D

@export var display_name: String = "Equipment"
@export var hold_distance: float = 26.0

@onready var interaction_area: Interactable = $InteractionArea

var holder: CharacterBody2D = null
var is_on := false


func _ready() -> void:
	interaction_area.interaction_name = "Pick up " + display_name


func _interact(player: CharacterBody2D) -> void:
	player.pick_up(self)


func pick_up(by: CharacterBody2D) -> void:
	holder = by
	interaction_area.set_deferred("monitorable", false)
	_follow_holder()


func drop() -> void:
	if holder == null:
		return
	global_position = holder.global_position
	holder = null
	interaction_area.set_deferred("monitorable", true)


func use() -> void:
	is_on = not is_on
	_on_toggled()


func _on_toggled() -> void:
	pass


func _physics_process(_delta: float) -> void:
	if holder != null:
		_follow_holder()


func _follow_holder() -> void:
	global_position = holder.global_position + holder.facing_direction * hold_distance
