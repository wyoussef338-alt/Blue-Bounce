extends Area2D

const SPIKE_SCENE := preload("res://scenes/spike.tscn")

@export var left_x := 20.0
@export var right_x := 1132.0
@export var switch_y := 320.0
@export var hop_time := 6.0
@export var cooldown := 3.0
@export var drop_height := 500.0
@export var only_in_rage := true

var _on_left := true
var _ready_to_press := true
var _timer := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_place()


func _process(delta: float) -> void:
	var boss = get_tree().get_first_node_in_group("boss")
	var active: bool = boss != null and (boss._rage or not only_in_rage)
	visible = _ready_to_press and active
	if not visible:
		return
	_timer += delta
	if _timer >= hop_time:
		_hop()


func _place() -> void:
	position = Vector2(left_x if _on_left else right_x, switch_y)


func _hop() -> void:
	_on_left = not _on_left
	_place()
	_timer = 0.0
	_ready_to_press = true
	scale = Vector2.ZERO
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.2)


func _on_body_entered(body: Node2D) -> void:
	if not visible or not _ready_to_press or not body.is_in_group("player"):
		return
	var boss := get_tree().get_first_node_in_group("boss") as Node2D
	if boss == null:
		return
	_ready_to_press = false
	Sfx.play("scar")
	_drop_on(boss)
	await get_tree().create_timer(cooldown).timeout
	_hop()


func _drop_on(boss: Node2D) -> void:
	var spike := SPIKE_SCENE.instantiate()
	spike.flips_each_way = 0
	spike.monitoring = false
	get_parent().add_child(spike)
	spike.global_position = Vector2(boss.global_position.x, boss.global_position.y - drop_height)
	var t := create_tween()
	t.tween_property(spike, "global_position:y", boss.global_position.y - 40.0, 0.6) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	if is_instance_valid(boss):
		boss.trap_hit()
	spike.queue_free()


func _draw() -> void:
	draw_rect(Rect2(-20.0, -60.0, 40.0, 120.0), Color(0.9, 0.2, 0.2))
	draw_rect(Rect2(-20.0, -60.0, 40.0, 120.0), Color(1.0, 0.9, 0.9), false, 3.0)
