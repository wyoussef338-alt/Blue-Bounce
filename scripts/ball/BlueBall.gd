class_name BlueBall
extends RigidBody2D

@export_group("Rolling")
@export var torque_power := 6000.0
@export var max_roll_speed := 30.0

@export_group("Jump")
@export var jump_power := 450.0

@export_group("Ground Check")
@export var ground_margin := 4.0

@export_group("Reset")
@export var fall_limit_y := 600.0

@export var max_hearts := 2
@export var invulnerable_time := 1.0
@export var knockback := 350.0

var hearts := 2
var _invulnerable := false
var hurt_time := 0.0

@onready var _ray: RayCast2D = $GroundRay
@onready var _shape: CollisionShape2D = $CollisionShape2D

var _safe_pos := Vector2.ZERO
var _respawn_requested := false

var grounded := false
var radius := 16.0
var start_position := Vector2.ZERO
var _last_ground_pos := Vector2.ZERO
var _reset_requested := false
var _bounce_requested := 0.0
var _dead := false


func _ready() -> void:
	radius = (_shape.shape as CircleShape2D).radius
	_ray.target_position = Vector2(0.0, radius + ground_margin)
	start_position = global_position
	_last_ground_pos = start_position
	add_to_group("player")
	hearts = max_hearts
	_safe_pos = start_position

func _physics_process(delta: float) -> void:
	hurt_time = maxf(hurt_time - delta, 0.0)
	if _dead:
		return

	grounded = is_on_ground()
	if grounded:
		_safe_pos = global_position
		_last_ground_pos = global_position + Vector2(0.0, radius - 10.0)

	if global_position.y > fall_limit_y:
		_fall()
		return

	if Input.is_action_just_pressed("reset"):
		_reset_requested = true
		return

	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0 and dir * angular_velocity < max_roll_speed:
		apply_torque(dir * torque_power)

	if Input.is_action_just_pressed("jump") and grounded:
		Sfx.play("jump")
		var cancel_fall := maxf(linear_velocity.y, 0.0) * mass
		apply_central_impulse(Vector2.UP * (jump_power + cancel_fall))

func bounce(force: float) -> void:
	_bounce_requested = force


func hit_hazard(from_pos: Vector2) -> void:
	if _dead or _invulnerable:
		return

	hearts -= 1
	Sfx.play("cry")

	if hearts <= 0:
		_dead = true
		Sfx.play("hurt")
		await get_tree().create_timer(2.0).timeout
		RunManager.register_death(global_position, false)
		return

	_invulnerable = true
	hurt_time = 1.0
	var dir := (global_position - from_pos).normalized()
	apply_central_impulse(dir * knockback * mass)

	var tween := create_tween()
	tween.set_loops(5)
	tween.tween_property(self, "modulate:a", 0.3, 0.1)
	tween.tween_property(self, "modulate:a", 1.0, 0.1)

	await get_tree().create_timer(invulnerable_time).timeout
	_invulnerable = false
	modulate.a = 1.0

func _fall() -> void:
	if _dead or _respawn_requested:
		return

	hearts -= 1
	if hearts <= 0:
		_die()
		return

	Sfx.play("cry")
	hurt_time = 1.0
	_respawn_requested = true
	_invulnerable = true
	await get_tree().create_timer(invulnerable_time).timeout
	_invulnerable = false

func _die() -> void:
	_dead = true
	RunManager.register_death(_last_ground_pos, true)


func is_on_ground() -> bool:
	_ray.global_rotation = 0.0
	_ray.force_raycast_update()
	return _ray.is_colliding()


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if _reset_requested:
		_reset_requested = false
		state.transform = Transform2D(0.0, start_position)
		state.linear_velocity = Vector2.ZERO
		state.angular_velocity = 0.0
	if _respawn_requested:
		_respawn_requested = false
		state.transform = Transform2D(0.0, _safe_pos)
		state.linear_velocity = Vector2.ZERO
		state.angular_velocity = 0.0
	if _bounce_requested > 0.0:
		state.linear_velocity.y = -_bounce_requested
		_bounce_requested = 0.0
