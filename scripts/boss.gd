extends Area2D

const MINION_SCENE := preload("res://scenes/spike.tscn")

@export var hearts := 4
@export var rage_at_hearts := 2
@export var flips_each_way := 2
@export var flip_time := 0.6
@export var pause_time := 0.2
@export var side := 120.0
@export var stomp_margin := 30.0
@export var stomp_bounce := 800.0

@export_group("Rain")
@export var rain_interval := 0.7
@export var arena_left := 100.0
@export var arena_right := 1000.0
@export var sky_y := -100.0
@export var ground_y := 380.0

@export_file("*.tscn") var next_scene := "res://scenes/ending.tscn"

var _dying := false
var _rage := false
var _invulnerable := false


func _ready() -> void:
	add_to_group("boss")
	body_entered.connect(_on_body_entered)
	await get_tree().create_timer(2.0).timeout
	_roll_loop()


func _roll_loop() -> void:
	var dir := 1.0
	while not _dying and not _rage:
		for i in flips_each_way:
			if _dying or _rage:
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


func _start_rage() -> void:
	_rage = true
	await get_tree().create_timer(0.8).timeout
	while not _dying:
		_drop_spike()
		await get_tree().create_timer(rain_interval).timeout


func _drop_spike() -> void:
	var m := MINION_SCENE.instantiate()
	m.flips_each_way = 0
	m.hearts = 1
	m.add_to_group("minion")
	get_parent().add_child(m)
	m.global_position = Vector2(randf_range(arena_left, arena_right), sky_y)
	var t := create_tween()
	t.tween_property(m, "global_position:y", ground_y - 11.55, 0.8) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	await get_tree().create_timer(1.5).timeout
	if is_instance_valid(m) and not m._dying:
		m._die()


func _on_body_entered(body: Node2D) -> void:
	var ball := body as BlueBall
	if ball == null or _dying or _invulnerable:
		return
	if _is_stomp(ball):
		_take_stomp(ball)
	else:
		ball.hit_hazard(global_position)
		var face := get_node_or_null("Face")
		if face:
			face.show_smirk()


func _is_stomp(ball: BlueBall) -> bool:
	var above := ball.global_position.y < global_position.y - stomp_margin
	var falling := ball.linear_velocity.y > 20.0
	return above and falling


func _take_stomp(ball: BlueBall) -> void:
	hearts -= 1
	Sfx.play("hurt")
	ball.bounce(stomp_bounce)
	var face := get_node_or_null("Face")
	if face:
		face.show_hit()
	_after_hit()


func trap_hit() -> void:
	if _dying or _invulnerable:
		return
	hearts -= 1
	Sfx.play("hurt")
	var face := get_node_or_null("Face")
	if face:
		face.show_hit()
	_after_hit()


# مشترك بين الدوس والزرار
func _after_hit() -> void:
	if hearts <= 0:
		_die()
		return
	if hearts <= rage_at_hearts and not _rage:
		_start_rage()
	_invulnerable = true
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.3, 0.08)
	t.tween_property(self, "modulate:a", 1.0, 0.08)
	t.set_loops(3)
	await t.finished
	_invulnerable = false


func _die() -> void:
	if _dying:
		return
	_dying = true
	set_deferred("monitoring", false)
	get_tree().call_group("minion", "queue_free")
	Sfx.play("cry")
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 1.2)
	await t.finished
	RunManager.level_completed()
	get_tree().call_deferred("change_scene_to_file", next_scene)
