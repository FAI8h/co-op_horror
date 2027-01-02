class_name EMFReader
extends Equipment

@export var level_2_distance: float = 300.0
@export var level_3_distance: float = 220.0
@export var level_4_distance: float = 140.0
@export var level_5_distance: float = 70.0

const BEEP_INTERVALS: Array[float] = [0.8, 0.5, 0.3, 0.12]
const LEVEL_COLORS: Array[Color] = [
	Color.GREEN, Color.YELLOW_GREEN, Color.YELLOW, Color.ORANGE, Color.RED
]

@onready var emf_frames: AnimatedSprite2D = $AnimatedSprite2D
@onready var glow: PointLight2D = $Glow
@onready var beep: AudioStreamPlayer2D = $Beep

var current_level := 1
var beep_timer := 0.0


func _ready() -> void:
	super()
	emf_frames.stop()
	# glow.texture = _make_glow()
	# beep.stream = _make_beep()
	_on_toggled()


func _process(delta: float) -> void:
	if not is_on:
		return
	set_emf_level(_read_level())
	if current_level < 2:
		beep_timer = 0.0
		return
	beep_timer -= delta
	if beep_timer <= 0.0:
		beep.play()
		beep_timer = BEEP_INTERVALS[current_level - 2]


func _read_level() -> int:
	var ghost := get_tree().get_first_node_in_group("ghost") as Node2D
	if ghost == null:
		return 1
	var distance := global_position.distance_to(ghost.global_position)
	if distance <= level_5_distance:
		return 5
	if distance <= level_4_distance:
		return 4
	if distance <= level_3_distance:
		return 3
	if distance <= level_2_distance:
		return 2
	return 1


func set_emf_level(level: int) -> void:
	current_level = clampi(level, 1, 5)
	emf_frames.frame = current_level - 1
	glow.color = LEVEL_COLORS[current_level - 1]


func _on_toggled() -> void:
	emf_frames.modulate = Color.WHITE if is_on else Color(0.5, 0.5, 0.5)
	glow.enabled = is_on
	beep_timer = 0.0
	set_emf_level(1)


# func _make_glow() -> GradientTexture2D:
# 	var gradient := Gradient.new()
# 	gradient.set_color(0, Color.WHITE)
# 	gradient.set_color(1, Color(1, 1, 1, 0))
# 	var texture := GradientTexture2D.new()
# 	texture.gradient = gradient
# 	texture.fill = GradientTexture2D.FILL_RADIAL
# 	texture.fill_from = Vector2(0.5, 0.5)
# 	texture.fill_to = Vector2(1, 0.5)
# 	return texture


# func _make_beep() -> AudioStreamWAV:
# 	var rate := 22050
# 	var samples := int(rate * 0.06)
# 	var data := PackedByteArray()
# 	data.resize(samples * 2)
# 	for i in samples:
# 		var fade := 1.0 - float(i) / samples
# 		var value := sin(TAU * 1400.0 * i / rate) * fade * 0.4
# 		data.encode_s16(i * 2, int(value * 32767))
# 	var stream := AudioStreamWAV.new()
# 	stream.format = AudioStreamWAV.FORMAT_16_BITS
# 	stream.mix_rate = rate
# 	stream.data = data
# 	return stream