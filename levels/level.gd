extends Node2D

const SCAR_SCENE := preload("res://scenes/scar.tscn")

const PAUSE_SCENE := preload("res://scenes/pause_menu.tscn")
@export var unlimited_deaths := false

func _ready() -> void:
	if unlimited_deaths:
		RunManager.deaths_in_level = 0
	await get_tree().physics_frame
	for pos in RunManager.get_scars_for_current_level():
		var scar := SCAR_SCENE.instantiate()
		add_child(scar)
		scar.position = _snap_to_ground(pos)

func _snap_to_ground(pos: Vector2) -> Vector2:
	var space := get_world_2d().direct_space_state
	var query := PhysicsRayQueryParameters2D.create(pos, pos + Vector2(0.0, 400.0))
	var player := get_tree().get_first_node_in_group("player")
	if player:
		query.exclude = [player.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return pos
	return hit.position + Vector2(0.0, -10.0)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not get_tree().paused:
		add_child(PAUSE_SCENE.instantiate())
		get_viewport().set_input_as_handled()
