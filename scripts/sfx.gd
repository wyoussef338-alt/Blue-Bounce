extends Node

const SOUNDS := {
	"jump": preload("res://audio/jump.wav"),
	"hurt": preload("res://audio/hitHurt.wav"),
	"scar": preload("res://audio/powerUp.wav"),
	"goal": preload("res://audio/goal.wav"),
	"cry": preload("res://audio/cry.wav"),
}


func play(sound_name: String, pitch_variation := 0.05) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = SOUNDS[sound_name]
	p.bus = "SFX"
	p.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
