extends Area2D

@export var bounce_force := 900.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Sfx.play("scar")
		body.bounce(bounce_force)

func _draw() -> void:
	draw_rect(Rect2(-30.0, -10.0, 60.0, 20.0), Color(1.0, 0.85, 0.2))
	draw_rect(Rect2(-30.0, -10.0, 60.0, 20.0), Color(0.7, 0.5, 0.0), false, 2.0)
