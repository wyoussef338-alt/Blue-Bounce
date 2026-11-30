extends Sprite2D

@export var tex_angry: Texture2D
@export var tex_blink: Texture2D
@export var tex_hit: Texture2D
@export var tex_see_you: Texture2D
@export var see_distance := 160.0

var _hit_time := 0.0
var _smirk_time := 0.0
var _blink_time := 0.0
var _next_blink := 2.0


func _ready() -> void:
	texture = tex_angry
	_next_blink = randf_range(1.0, 3.0)


func show_hit() -> void:
	_hit_time = 0.5


func show_smirk() -> void:
	_smirk_time = 0.8


func _process(delta: float) -> void:
	_hit_time = maxf(_hit_time - delta, 0.0)
	_smirk_time = maxf(_smirk_time - delta, 0.0)
	_blink_time = maxf(_blink_time - delta, 0.0)
	_next_blink -= delta
	if _next_blink <= 0.0:
		_blink_time = 0.12
		_next_blink = randf_range(2.0, 4.0)

	if _hit_time > 0.0:
		texture = tex_hit
	elif _blink_time > 0.0:
		texture = tex_blink
	elif _smirk_time > 0.0 or _is_player_near():
		texture = tex_see_you
	else:
		texture = tex_angry


func _is_player_near() -> bool:
	var p := get_tree().get_first_node_in_group("player") as Node2D
	return p != null and p.global_position.distance_to(global_position) < see_distance
