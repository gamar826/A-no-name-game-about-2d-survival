extends CharacterBody2D

@onready var legs: AnimatedSprite2D = get_node_or_null("legs")
@onready var head: Sprite2D = get_node_or_null("head")
@onready var body: Sprite2D = get_node_or_null("body")
@onready var front_arm: Sprite2D = find_child("front_arm")
@onready var back_arm: Sprite2D = get_node_or_null("back_arm")

@export var _speed: float = 100.0
@export var _fly_speed: float = 150.0
@export var _jump_speed: float = -240.0
const _gravity: float = 600.0

var is_flying: bool = false
var can_fly: bool = false # set by player_builder (Creative only)
var _last_jump_time: float = 0.0
@export var double_tap_window: float = 0.25 # Seconds allowed between taps
@export_group("Auto Step")
## Walk up one-block ledges. Hold Shift to stop at them instead
@export var auto_step: bool = true
@export var step_height: float = 16.5
## Pixels per second when walking up a ledge. Higher = snappier
@export_range(20.0, 600.0, 5.0) var step_speed: float = 110.0
var is_stepping: bool = false
@export_group("Knockback")
@export var can_be_knocked: bool = true
@export_range(0.0, 1.0, 0.05) var knock_resistance: float = 0.0
var speed_multiplier: float = 1.0 # lowered while drawing a bow
var _knock_x: float = 0.0
var _step_left: float = 0.0
@export var crouch_speed: float = 0.4 # multiplier while holding Shift
var block_size: float = 16.0 # set by player_builder

@export_group("Health")
@export_range(1, 40) var max_health: int = 20 # 2 = one heart
@export var safe_fall_tiles: float = 3.0
var health: int = 20
var invulnerable: bool = false # set by player_builder in Creative
var _peak_y: float = INF
signal died

var input_enabled: bool = true # false while a menu is open
var facing: float = 1.0 # 1 = right, -1 = left

func _physics_process(delta: float) -> void:
	if not input_enabled:
		velocity.x = 0.0
		velocity.y = 0.0 if is_flying else velocity.y + _gravity * delta
		_play_legs("idle")
		move_and_slide()
		_update_fall_damage()
		return
	_check_fly_toggle()
	if not can_fly:
		is_flying = false
	
	if is_stepping and (is_flying or Input.is_action_just_pressed("jump")):
		_end_step()
	if is_stepping:
		_continue_step(delta)
		return

	if is_flying:
		_handle_flight()
	else:
		if not is_on_floor():
			velocity.y += _gravity * delta
		_handle_jump()
		_handle_movement()
		_try_step_up(delta)
		if is_stepping:
			_continue_step(delta)
			return
		
	var walking = velocity.x
	velocity.x += _knock_x
	move_and_slide()
	if _knock_x != 0.0:
		velocity.x = walking
		_knock_x = move_toward(_knock_x, 0.0, 500.0 * delta)
	_update_fall_damage()
	
	# Automatically exit fly mode if you touch the ground
	if is_flying and is_on_floor():
		is_flying = false

func damage(amount: int) -> void:
	if invulnerable or health <= 0:
		return
	health = maxi(health - amount, 0)
	if health == 0:
		died.emit()

func heal(amount: int) -> void:
	health = mini(health + amount, max_health)

func reset_health() -> void:
	health = max_health
	_peak_y = INF

## One half heart per 8 px tile fallen beyond the safe height.
func _update_fall_damage() -> void:
	if is_flying:
		_peak_y = global_position.y
	elif is_on_floor():
		var tiles = (global_position.y - _peak_y) / block_size
		_peak_y = global_position.y
		if tiles > safe_fall_tiles:
			damage(ceili(tiles - safe_fall_tiles))
	else:
		_peak_y = minf(_peak_y, global_position.y)

func _enter_tree() -> void:
	health = max_health

func _try_step_up(delta: float) -> void:
	if not auto_step or Input.is_key_pressed(KEY_SHIFT) or not is_on_floor() or velocity.x == 0.0 or velocity.y < 0.0:
		return
	var ahead = Vector2(velocity.x * delta + signf(velocity.x), 0.0)
	var up = Vector2(0.0, -step_height)
	# Blocked ahead, but free one block higher
	if test_move(global_transform, ahead) and not test_move(global_transform, up) \
			and not test_move(global_transform.translated(up), ahead):
		is_stepping = true
		_step_left = step_height

## Rises a little each frame while still walking forward.
func _continue_step(delta: float) -> void:
	_handle_movement()
	if velocity.x == 0.0:
		_end_step()
		return
	_play_legs("run")
	var rise = minf(step_speed * delta, _step_left)
	if move_and_collide(Vector2(0.0, -rise)) != null:
		_end_step() # hit a ceiling
		return
	_step_left -= rise
	velocity.y = 0.0
	move_and_slide()
	_peak_y = global_position.y
	if _step_left <= 0.0:
		_end_step()

func _end_step() -> void:
	is_stepping = false
	_step_left = 0.0

func apply_knockback(push: Vector2) -> void:
	if not can_be_knocked or invulnerable:
		return
	push *= 1.0 - knock_resistance
	_end_step()
	_knock_x = push.x
	velocity.y = push.y

func _check_fly_toggle() -> void:
	if not can_fly:
		_last_jump_time = -10.0 # Survival: taps are only jumps
		return
	if Input.is_action_just_pressed("jump"):
		var current_time: float = Time.get_ticks_msec() / 1000.0
		if current_time - _last_jump_time <= double_tap_window:
			is_flying = not is_flying
			velocity.y = 0.0 # Reset vertical momentum when toggling
			_last_jump_time = 0.0 # Prevent triple-tap accidental toggle
		else:
			_last_jump_time = current_time

func _handle_flight() -> void:
	var dir_x: float = Input.get_axis("left", "right")
	# Uses "jump" for up and "down" (or "ui_down") for down
	var dir_y: float = Input.get_axis("jump", "down") 
	
	velocity = Vector2(dir_x, dir_y).normalized() * _fly_speed
	_play_legs("idle") # Keeps legs still while hovering/flying
	_update_facing(dir_x)

func _handle_jump() -> void:
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = _jump_speed

func _handle_movement() -> void:
	var dir: float = Input.get_axis("left", "right")
	velocity.x = dir * _speed * (crouch_speed if Input.is_key_pressed(KEY_SHIFT) else 1.0) * speed_multiplier
	
	if (velocity.x > 1.0 or velocity.x < -1.0) and is_on_floor():
		_play_legs("run")
	else:
		_play_legs("idle")
		
	_update_facing(dir)

func _update_facing(dir: float) -> void:
	if dir > 0:
		_set_facing(false, -3.5, 4.0)
	elif dir < 0:
		_set_facing(true, 3.5, -4.0)

func _set_facing(is_flipped: bool, front_x: float, back_x: float) -> void:
	facing = -1.0 if is_flipped else 1.0
	if _has_rig():
		return # the rig mirrors itself
	for part in [head, body, back_arm, front_arm, legs]:
		if part != null:
			part.flip_h = is_flipped
	# Inside arm_point, player_builder positions the arm instead
	if front_arm != null and front_arm.get_parent() == self:
		front_arm.position.x = front_x
	if back_arm != null:
		back_arm.position.x = back_x

func _has_rig() -> bool:
	return get_tree().get_first_node_in_group("character_rig") != null

func _play_legs(animation_name: StringName) -> void:
	if legs != null and not _has_rig():
		legs.play(animation_name)
