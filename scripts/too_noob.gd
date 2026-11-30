extends Control

@export var tex_angry: Texture2D
@export var tex_cry: Texture2D

const LINES := [
	["No, no, no... again?! Seriously?!", 4.0],
	["I lost all three of my hearts because of you!",4.0],
	["I told you to watch out for the triangles!", 3.0],
	["You are... such a noob!", 2.0],
	["Even the trampoline is tired of you.", 4.0],
	["Give me the controller. I'll play instead of you. I'm better than you anyway, heh!", 6.0],
	["Now you're going back to the very start, noob! Play like a man!", 5.0],
]

@onready var _ball: Control = $Ball
@onready var _face: TextureRect = $Ball/Face
@onready var _glow: TextureRect = $Glow
@onready var _label: Label = $Subtitle
@onready var _voice: AudioStreamPlayer = $Voice

var _done := false
var _fading := false
var _timer: SceneTreeTimer


func _ready() -> void:
	Music.stream_paused = true

	_ball.modulate = Color.BLACK
	_glow.modulate.a = 0.0
	_label.text = ""
	_face.texture = tex_cry
	_ball.pivot_offset = _ball.size / 2.0

	var fade_in := create_tween().set_parallel(true)
	fade_in.tween_property(_ball, "modulate", Color(0.55, 0.55, 0.65), 1.5)
	fade_in.tween_property(_glow, "modulate:a", 0.35, 1.5)

	_voice.play()
	for i in LINES.size():
		_label.text = LINES[i][0]
		_face.texture = tex_cry if i == 0 else tex_angry
		_pulse()
		_timer = get_tree().create_timer(LINES[i][1])
		await _timer.timeout
		if _done:
			return

	_fading = true
	var fade_out := create_tween().set_parallel(true)
	fade_out.tween_property(_ball, "modulate", Color.BLACK, 0.8)
	fade_out.tween_property(_glow, "modulate:a", 0.0, 0.8)
	fade_out.tween_property(_label, "modulate:a", 0.0, 0.8)
	await fade_out.finished
	_finish()


func _unhandled_input(event: InputEvent) -> void:
	if _done or _fading:
		return
	if event.is_action_pressed("ui_cancel"):
		_done = true
		if _timer != null:
			_timer.timeout.emit()
		_finish()


func _finish() -> void:
	_voice.stop()
	Music.stream_paused = false
	get_tree().change_scene_to_file(RunManager.FIRST_LEVEL)


func _pulse() -> void:
	var t := create_tween()
	t.tween_property(_ball, "scale", Vector2(1.08, 1.08), 0.1)
	t.tween_property(_ball, "scale", Vector2.ONE, 0.2)
