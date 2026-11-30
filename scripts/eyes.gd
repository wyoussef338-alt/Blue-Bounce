extends Sprite2D

@export var tex_idle: Texture2D
@export var tex_jump: Texture2D
@export var tex_blink: Texture2D
@export var tex_angry: Texture2D
@export var tex_cry: Texture2D
@export var look_amount := 3.0

@onready var _ball := get_parent() as BlueBall

var _blink_time := 0.0
var _next_blink := 2.0


func _ready() -> void:
	texture = tex_idle


func _process(delta: float) -> void:
	_update_face(delta)


func _update_face(delta: float) -> void:
	if _ball._dead:
		texture = tex_cry
		return
	if _ball.hurt_time > 0.0:
		texture = tex_cry
		return
	if not _ball.grounded:
		texture = tex_jump
		return
	_blink_time = maxf(_blink_time - delta, 0.0)
	_next_blink -= delta
	if _next_blink <= 0.0:
		_blink_time = 0.12
		_next_blink = randf_range(2.0, 4.0)
	texture = tex_blink if _blink_time > 0.0 else tex_idle
