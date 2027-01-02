extends Area2D

@export var interaction_action: String = "interact"
@onready var prompt: Label = get_tree().get_first_node_in_group(
	"interaction_prompt"
)
var nearby_interactables: Array[Interactable] = []
var current_interactable: Interactable = null


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

	prompt.hide()


func _process(_delta: float) -> void:
	_update_current_interactable()

	if Input.is_action_just_pressed(interaction_action):
		_try_interact()


func _on_area_entered(area: Area2D) -> void:
	if area is Interactable:
		nearby_interactables.append(area)


func _on_area_exited(area: Area2D) -> void:
	if area is Interactable:
		nearby_interactables.erase(area)


func _update_current_interactable() -> void:
	var closest: Interactable = null
	var closest_distance := INF

	for interactable in nearby_interactables:
		if not is_instance_valid(interactable) or not interactable.monitorable:
			continue

		var distance := global_position.distance_to(
			interactable.global_position
		)

		if distance < closest_distance:
			closest_distance = distance
			closest = interactable

	current_interactable = closest

	if current_interactable:
		prompt.show_for(current_interactable)
	else:
		prompt.hide_prompt()

func _try_interact() -> void:
	if current_interactable == null:
		return

	current_interactable.interact(get_parent() as CharacterBody2D)
