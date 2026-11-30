extends Node2D

@export var x_ratio := 0.2
@export var start_height := 0.0

const GRAVITY := 1400.0
const BOUNCE := -780.0
const RADIUS := 22.0

var pos := Vector2.ZERO
var vel := Vector2.ZERO


func _ready() -> void:
	var size := get_viewport_rect().size
	pos = Vector2(size.x * x_ratio, size.y - 80.0 - RADIUS - start_height)


func _process(delta: float) -> void:
	var floor_y := get_viewport_rect().size.y - 80.0
	vel.y += GRAVITY * delta
	pos += vel * delta
	if pos.y + RADIUS > floor_y:
		pos.y = floor_y - RADIUS
		vel.y = BOUNCE
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	var floor_y := size.y - 80.0
	var cx := size.x * x_ratio
	draw_rect(Rect2(cx - 50.0, floor_y, 100.0, 14.0), Color(1.0, 0.85, 0.2))
	draw_circle(pos, RADIUS, Color.WHITE)
