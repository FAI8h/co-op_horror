
extends CharacterBody2D

@export_group("Movement")
@export var move_speed: float = 200.0


func _physics_process(_delta: float) -> void:
    var direction := _get_movement_direction()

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
