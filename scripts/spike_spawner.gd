extends Node2D

const SPIKE_SCENE := preload("res://scenes/spike.tscn")

@export var sky_height := 500.0
@export var fall_time := 0.6
@export var respawn_delay := 1.0
@export var spike_hearts := 1
@export var flips := 3
@export var max_spawns := 0

var _spawns := 0


func _ready() -> void:
	await get_tree().physics_frame
	_spawn()


func _spawn() -> void:
	if max_spawns > 0 and _spawns >= max_spawns:
		return
	_spawns += 1

	var spike := SPIKE_SCENE.instantiate()
	spike.flips_each_way = 0
	spike.hearts = spike_hearts
	get_parent().add_child(spike)
	spike.global_position = global_position + Vector2(0.0, -sky_height)
	spike.died.connect(_on_spike_died)

	var t := create_tween()
	t.tween_property(spike, "global_position:y", global_position.y, fall_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished

	if is_instance_valid(spike) and not spike._dying:
		spike.flips_each_way = flips
		spike._roll_loop()


func _on_spike_died() -> void:
	await get_tree().create_timer(respawn_delay).timeout
	_spawn()
