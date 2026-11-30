extends Area2D

@export_file("*.tscn") var next_level := ""

var _done := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _done or not body.is_in_group("player"):
		return
	_done = true
	Sfx.play("goal")
	RunManager.level_completed()
	if next_level == "":

		RunManager.reset_run()
		get_tree().call_deferred("change_scene_to_file", RunManager.FIRST_LEVEL)
	else:
		get_tree().call_deferred("change_scene_to_file", next_level)
