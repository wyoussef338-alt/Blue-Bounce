extends Node

signal scar_created(level_path: String, pos: Vector2)
signal too_noob

const MAX_DEATHS := 3
const FIRST_LEVEL := "res://levels/level_1.tscn"

var deaths_in_level := 0
var scars := {}

func register_death(pos: Vector2, spawn_scar := true) -> void:
	var level_path := get_tree().current_scene.scene_file_path
	deaths_in_level += 1

	if deaths_in_level < MAX_DEATHS:
		if spawn_scar:
			if not scars.has(level_path):
				scars[level_path] = []
			scars[level_path].append(pos)
			scar_created.emit(level_path, pos)
		get_tree().call_deferred("reload_current_scene")
	else:
		too_noob.emit()
		reset_run()
		get_tree().call_deferred("change_scene_to_file", "res://scenes/too_noob.tscn")

func get_scars_for_current_level() -> Array:
	var level_path := get_tree().current_scene.scene_file_path
	return scars.get(level_path, [])

func level_completed() -> void:
	var level_path := get_tree().current_scene.scene_file_path
	scars.erase(level_path)
	deaths_in_level = 0

func reset_run() -> void:
	scars.clear()
	deaths_in_level = 0
