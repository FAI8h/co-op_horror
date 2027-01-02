
extends CharacterBody2D

@export_group("Movement")
@export var move_speed: float = 200.0
@export var acceleration: float = 1000.0
@export var deceleration: float = 1400.0
@export var sprint_multiplier : float = 2.0
@export var crouching_multiplier : float = 0.5
var sprinting : bool = false
var crouching : bool = false

@export_group("Flashlight")
@export var turn_smoothing: float = 12.0
@export var facing_direction : Vector2 = Vector2.DOWN
@onready var flashlight: PointLight2D = $Flashlight

var held_item: Equipment = null

func _enter_tree() -> void:
	# The node is named after the peer that controls it.
	set_multiplayer_authority(name.to_int())


func _ready() -> void:
	add_to_group("players")

	var mine := is_multiplayer_authority()
	set_physics_process(mine)
	set_process_unhandled_input(mine)
	$Camera2D.enabled = mine

	if mine:
		add_to_group("local_player")
		$Camera2D.make_current()
	else:
		$InteractionArea.process_mode = Node.PROCESS_MODE_DISABLED
		$ColorRect.color = Color(0.1, 0.4, 0.8)
func _physics_process(delta: float) -> void:
	var direction := _get_movement_direction()

	_update_facing(direction, delta)
	_handle_movement(direction, delta)


func _get_movement_direction() -> Vector2:
	return Input.get_vector(
		"left",
		"right",
		"up",
		"down"
	)


func _update_facing(direction: Vector2, delta: float) -> void:
	if direction != Vector2.ZERO:
		facing_direction = direction.normalized()

		var target_rotation := facing_direction.angle() + PI / 2

		flashlight.rotation = lerp_angle(
			flashlight.rotation,
			target_rotation,
			1.0 - exp(-turn_smoothing * delta)
		)

func _get_speed() -> float:
	if not crouching and sprinting:
		return move_speed * sprint_multiplier
	elif crouching:
		return move_speed * crouching_multiplier
	else:
		return move_speed


func _handle_movement(direction: Vector2, delta: float) -> void:
	var target_velocity := direction * _get_speed()

	var rate := acceleration if direction != Vector2.ZERO else deceleration

	velocity = velocity.move_toward(
		target_velocity,
		rate * delta
	)

	move_and_slide()



# func pick_up(item: Equipment) -> void:
# 	if item.holder != null:
# 		return
# 	drop_item()
# 	held_item = item
# 	item.pick_up(self)


# func drop_item() -> void:
# 	if held_item == null:
# 		return
# 	held_item.drop()
# 	held_item = null


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("flashlight") and not event.is_echo():
		flashlight.enabled = not flashlight.enabled
	
	if event.is_action_pressed("sprint") and not event.is_echo():
		sprinting = true

	if event.is_action_released("sprint") and not event.is_echo():
		sprinting = false
	
	if event.is_action_pressed("crouch-hold") and not event.is_echo():
		crouching = true

	if event.is_action_released("crouch-hold") and not event.is_echo():
		crouching = false

	if event.is_action_pressed("crouch-toggle") and not event.is_echo():
		crouching = !crouching

	if event.is_action_pressed("drop") and not event.is_echo():
		if held_item != null:
			held_item.request_drop()

	if event.is_action_pressed("use") and held_item != null:
		held_item.request_use()