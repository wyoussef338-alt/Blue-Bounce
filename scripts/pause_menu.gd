extends CanvasLayer

const OPTIONS_SCENE := preload("res://scenes/options.tscn")
const MENU_SCENE := "res://scenes/main_menu.tscn"

@onready var resume_button: Button = %ResumeButton
@onready var options_button: Button = %OptionsButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	get_tree().paused = true
	resume_button.pressed.connect(_resume)
	options_button.pressed.connect(_on_options_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	resume_button.grab_focus()


func _resume() -> void:
	get_tree().paused = false
	queue_free()


func _on_options_pressed() -> void:
	var options := OPTIONS_SCENE.instantiate()
	add_child(options)
	options.closed.connect(options_button.grab_focus)


func _on_menu_pressed() -> void:
	get_tree().paused = false
	RunManager.reset_run()
	get_tree().change_scene_to_file(MENU_SCENE)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_resume()
		get_viewport().set_input_as_handled()
