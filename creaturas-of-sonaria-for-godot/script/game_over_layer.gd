extends CanvasLayer

@onready var retry_button: Button = $ColorRect/CenterContainer/VBoxContainer/RetryButton

func _ready() -> void:
	visible = false 
	retry_button.pressed.connect(_on_retry_pressed)

func show_menu() -> void:
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true 

func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ecenas/main_menu.tscn")
