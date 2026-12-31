extends PointLight2D

@onready var light_switch : Button = $"../Light"

var on : bool = false

func _ready() -> void:
	enabled = false


func _on_light_toggled(toggled_on: bool) -> void:
	enabled = toggled_on
	on = toggled_on
	light_switch.text = "ON" if not on else "OFF" 
