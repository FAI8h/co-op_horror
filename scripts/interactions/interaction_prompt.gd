extends Label

@export var vertical_offset: float = 32.0

var target: Node2D


func _ready() -> void:
	hide()


func show_for(interactable: Node2D) -> void:
	target = interactable
	text = "E - " + interactable.get_interaction_text()
	show()


func hide_prompt() -> void:
	target = null
	hide()


func _process(_delta: float) -> void:
	if not is_instance_valid(target):
		hide_prompt()
		return

	var screen_position := (
		get_viewport().get_canvas_transform()
		* target.global_position
	)

	position = screen_position - Vector2(
		size.x / 2.0,
		vertical_offset + size.y
	)
