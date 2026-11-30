extends Area2D

signal died

@export var flips_each_way := 3
@export var flip_time := 0.5
@export var pause_time := 0.15
@export var side := 40.0

@export_group("Stomp")
@export var stompable := true
@export var hearts := 2
@export var stomp_margin := 18.0
@export var stomp_bounce := 500.0

var _invulnerable := false
var _dying := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_roll_loop()


func _roll_loop() -> void:
	if flips_each_way <= 0:
		return
	var dir := 1.0
	while not _dying:
		for i in flips_each_way:
			if _dying:
				return
			await _flip(dir)
		dir *= -1.0


func _flip(dir: float) -> void:
	var r := side / (2.0 * sqrt(3.0))
	var pivot := position + Vector2(dir * side / 2.0, r)
	var offset := position - pivot
	var start_rot := rotation
	var tween := create_tween()
	tween.tween_method(func(a: float) -> void:
		rotation = start_rot + a
		position = pivot + offset.rotated(a)
	, 0.0, dir * deg_to_rad(120.0), flip_time)
	await tween.finished
	await get_tree().create_timer(pause_time).timeout


func _on_body_entered(body: Node2D) -> void:
	var ball := body as BlueBall
	if ball == null or _dying or _invulnerable:
		return
	if stompable and _is_stomp(ball):
		_take_stomp(ball)
	else:
		ball.hit_hazard(global_position)
		$Face.show_smirk()


func _is_stomp(ball: BlueBall) -> bool:
	var above := ball.global_position.y < global_position.y - stomp_margin
	var falling := ball.linear_velocity.y > 20.0
	return above and falling


func _take_stomp(ball: BlueBall) -> void:
	hearts -= 1
	$Face.show_hit()
	Sfx.play("hurt")
	ball.bounce(stomp_bounce)
	if hearts <= 0:
		_die()
		return
	_invulnerable = true
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.3, 0.08)
	t.tween_property(self, "modulate:a", 1.0, 0.08)
	t.set_loops(2)
	await t.finished
	_invulnerable = false


func _die() -> void:
	died.emit()
	_dying = true
	set_deferred("monitoring", false)
	var t := create_tween()
	t.tween_property(self, "scale", Vector2.ZERO, 0.25)
	await t.finished
	queue_free()
