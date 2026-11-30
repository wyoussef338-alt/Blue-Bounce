extends Control

@export var tex_happy: Texture2D

@onready var _face: TextureRect = $Ball/Face
@onready var _ball: Control = $Ball


func _ready() -> void:
	RunManager.reset_run()
	_face.texture = tex_happy
	_ball.pivot_offset = _ball.size / 2.0
	var t := create_tween().set_loops()
	t.tween_property(_ball, "position:y", _ball.position.y - 30.0, 0.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(_ball, "position:y", _ball.position.y, 0.4) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		get_tree().change_scene_to_file(RunManager.FIRST_LEVEL)
