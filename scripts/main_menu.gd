extends Control

const OPTIONS_SCENE := preload("res://scenes/options.tscn")

@onready var play_button: Button = %PlayButton
@onready var options_button: Button = %OptionsButton
@onready var title: Label = %Title


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	options_button.pressed.connect(_on_options_pressed)
	play_button.grab_focus()
	_pulse_title()


func _pulse_title() -> void:
	await get_tree().process_frame
	title.pivot_offset = title.size / 2.0
	var t := create_tween().set_loops()
	t.tween_property(title, "scale", Vector2(1.06, 1.06), 0.7).set_trans(Tween.TRANS_SINE)
	t.tween_property(title, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)


func _on_play_pressed() -> void:
	RunManager.reset_run()
	get_tree().change_scene_to_file(RunManager.FIRST_LEVEL)


func _on_options_pressed() -> void:
	var options := OPTIONS_SCENE.instantiate()
	add_child(options)
	options.closed.connect(play_button.grab_focus)
