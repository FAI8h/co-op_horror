extends Control

const SEGMENTS := 5
const EMPTY := Color(0.15, 0.15, 0.15, 0.9)

var player: CharacterBody2D = null
var level := -1


func _ready() -> void:
	size = Vector2(40, 200)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


func _process(_delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("local_player")
		return

	var reader := player.held_item as EMFReader
	visible = reader != null
	if reader == null:
		return

	var screen := get_viewport_rect().size
	position = Vector2(screen.x - size.x - 24, (screen.y - size.y) / 2)

	var new_level := reader.current_level if reader.is_on else 0
	if new_level != level:
		level = new_level
		queue_redraw()


func _draw() -> void:
	var gap := 4.0
	var height := (size.y - gap * (SEGMENTS - 1)) / SEGMENTS

	# Segment 0 is the bottom one.
	for i in SEGMENTS:
		var y := size.y - height - i * (height + gap)
		var color := EMFReader.LEVEL_COLORS[i] if i < level else EMPTY
		draw_rect(Rect2(0, y, size.x, height), color)

	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(0, -10), "EMF %d" % level, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14)
