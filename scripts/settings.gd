extends Node

const SAVE_PATH := "user://settings.cfg"

var master := 1.0
var sfx := 1.0
var muted := false


func _ready() -> void:
	load_settings()
	apply()


func apply() -> void:
	var master_idx := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(master_idx, linear_to_db(maxf(master, 0.0001)))
	AudioServer.set_bus_mute(master_idx, muted)
	var sfx_idx := AudioServer.get_bus_index("SFX")
	if sfx_idx != -1:
		AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(maxf(sfx, 0.0001)))


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master)
	cfg.set_value("audio", "sfx", sfx)
	cfg.set_value("audio", "muted", muted)
	cfg.save(SAVE_PATH)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	master = cfg.get_value("audio", "master", 1.0)
	sfx = cfg.get_value("audio", "sfx", 1.0)
	muted = cfg.get_value("audio", "muted", false)
