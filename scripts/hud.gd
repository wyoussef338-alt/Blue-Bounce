extends CanvasLayer

@export var heart_texture: Texture2D
@export var heart_size := 40.0

@onready var _box: HBoxContainer = $Hearts

var _ball: BlueBall
var _shown := -1


func _ready() -> void:
	if heart_texture == null:
		push_warning("HUD: Heart Texture is empty")


func _process(_delta: float) -> void:
	if _ball == null or not is_instance_valid(_ball):
		_ball = get_tree().get_first_node_in_group("player") as BlueBall

	# مفيش كورة (زي مشهد too_noob): اخفي القلوب
	if _ball == null:
		_box.visible = false
		return

	_box.visible = true
	_refresh(_ball.hearts)


func _refresh(count: int) -> void:
	if count == _shown:
		return
	_shown = count
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	for i in count:
		var h := TextureRect.new()
		h.texture = heart_texture
		h.custom_minimum_size = Vector2(heart_size, heart_size)
		h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_box.add_child(h)
