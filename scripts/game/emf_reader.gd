
extends Node2D

@export var ghost: Node2D

# Distance thresholds in pixels
@export var level_2_distance: float = 300.0
@export var level_3_distance: float = 220.0
@export var level_4_distance: float = 140.0
@export var level_5_distance: float = 70.0

@onready var emf_frames: AnimatedSprite2D = $AnimatedSprite2D

var current_level: int = 1


func _ready() -> void:
    emf_frames.stop()
    set_emf_level(1)


func _process(_delta: float) -> void:
    if not is_instance_valid(ghost):
        set_emf_level(1)
        return

    var distance := global_position.distance_to(
        ghost.global_position
    )

    var level := 1

    if distance <= level_5_distance:
        level = 5
    elif distance <= level_4_distance:
        level = 4
    elif distance <= level_3_distance:
        level = 3
    elif distance <= level_2_distance:
        level = 2

    set_emf_level(level)


func set_emf_level(level: int) -> void:
    level = clampi(level, 1, 5)

    if current_level == level:
        return

    current_level = level
    emf_frames.frame = level - 1
