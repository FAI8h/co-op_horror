
extends CharacterBody2D

@export_group("Movement")
@export var move_speed: float = 200.0

@onready var flashlight: PointLight2D = $Flashlight

var facing_direction := Vector2.DOWN

func _physics_process(_delta: float) -> void:
	var direction := _get_movement_direction()
	if direction != Vector2.ZERO:
		facing_direction = direction.normalized()

		flashlight.rotation = (
			facing_direction.angle() + PI / 2
		)
	_handle_movement(direction)



func _get_movement_direction() -> Vector2:
	var input_direction := Input.get_vector(
		"left",
		"right",
		"up",
        "down"
	)

	return input_direction


func _handle_movement(direction: Vector2) -> void:
	velocity = direction * move_speed
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("flashlight") and not event.is_echo():
		flashlight.enabled = not flashlight.enabled
