extends Node

@onready var sky : CanvasModulate = $Sky

var ON : bool = false

func _ready() -> void:
	_night()



func _on_button_pressed() -> void:
	if not ON : 
		_day()
		ON = !ON
	else:
		_night()
		ON = !ON


func _day() -> void:
	sky.color = Color.WHITE
	


func _night() -> void:
	sky.color = Color.BLACK
