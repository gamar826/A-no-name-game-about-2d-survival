@tool
class_name CharacterRig
extends Node2D
## Put the six parts under this node, facing RIGHT, and assign them below.

enum Part { HEAD, BODY, FRONT_ARM, BACK_ARM, FRONT_LEG, BACK_LEG }

@export_group("Parts")
@export var head: Node2D
@export var body: Node2D
@export var front_arm: Node2D
@export var back_arm: Node2D
@export var front_leg: Node2D
@export var back_leg: Node2D
## Moves each Sprite2D's origin to its joint (shoulder, hip, neck, waist)
@export var auto_pivot: bool = true

@export_group("Behaviour")
@export var face_mouse: bool = true
@export var head_look: bool = true
@export var head_look_limit: float = 35.0
## Walking speed at which the walk cycle plays at normal rate
@export var walk_reference_speed: float = 100.0
@export var blend_speed: float = 18.0
## Hold a key to play an animation, e.g. { 66: "bow" } (66 = B)
@export var key_animations: Dictionary = {KEY_B: "bow"}

@export_group("Animations")
## Multiplies every animation's speed
@export_range(0.05, 5.0, 0.05) var animation_speed: float = 1.0
## Tick to throw away your edits and restore the default list
@export var reset_to_defaults: bool = false:
	set(value):
		if value and Engine.is_editor_hint():
			animations = _typed(default_animations())
			notify_property_list_changed()
## The defaults are listed here when you open the scene. Edit or add freely
@export var animations: Array[RigAnimation] = []

var _library: Dictionary = {}
var _parts: Array[Node2D] = []
var _rest: Array = []
var _player: CharacterBody2D
var _walk = 0.0
var _size = Vector2.ONE
var _clock = 0.0
var _action: RigAnimation
var _action_time = 0.0

func _ready() -> void:
	if Engine.is_editor_hint():
		set_process(false)
		_fill_defaults()
		return
	add_to_group("character_rig")
	_size = scale.abs()
	_player = get_parent() as CharacterBody2D
	_parts = [head, body, front_arm, back_arm, front_leg, back_leg]
	for i in _parts.size():
		var node = _parts[i]
		if node != null and auto_pivot and node is Sprite2D and node.texture != null:
			# head and body hinge at the bottom, limbs at the top
			var shift = Vector2(0, node.get_rect().size.y * 0.5 * (1.0 if i <= Part.BODY else -1.0))
			node.offset -= shift
			node.position += shift * node.scale
			for child in node.get_children():
				if child is Node2D:
					child.position -= shift
		_rest.append([node.position, node.rotation] if node != null else null)
	for animation in default_animations() + animations:
		_library[animation.name] = animation

static func _typed(list: Array) -> Array[RigAnimation]:
	var typed: Array[RigAnimation] = []
	typed.assign(list)
	return typed

## Adds any missing default to the Inspector list (save the scene to keep them).
func _fill_defaults() -> void:
	var list = animations.duplicate()
	for animation: RigAnimation in default_animations():
		if not list.any(func(a): return a != null and a.name == animation.name):
			list.append(animation)
	animations = list
	notify_property_list_changed()

## Plays a one-off or looping animation on top of the current movement.
func play_animation(animation_name: StringName) -> void:
	if _library.has(animation_name):
		_action = _library[animation_name]
		_action_time = 0.0

func stop_animation() -> void:
	_action = null

func _process(delta: float) -> void:
	if _player == null:
		return
	var mouse = get_global_mouse_position()
	var enabled: bool = _player.get("input_enabled")
	if face_mouse and enabled and absf(mouse.x - _player.global_position.x) > 2.0:
		_player.set("facing", signf(mouse.x - _player.global_position.x))
	var facing: float = _player.get("facing")
	# Set the basis directly: a negative "scale.x" does not stick in Godot
	transform = Transform2D(Vector2(_size.x * facing, 0), Vector2(0, _size.y), position)
	_clock += delta
	var speed = _player.velocity.x * facing
	_walk += delta * speed / walk_reference_speed # backwards when moving away

	var pose: Array = []
	for i in 6:
		pose.append([0.0, Vector2.ZERO])
	var crouching = enabled and Input.is_key_pressed(KEY_SHIFT)
	if bool(_player.get("is_flying")):
		_apply(pose, &"fly", _clock)
	elif not _player.is_on_floor() and not _player.get("is_stepping"):
		_apply(pose, &"jump", _clock)
	elif absf(_player.velocity.x) > 5.0:
		_apply(pose, &"walk", _walk)
	else:
		_apply(pose, &"idle", _clock)
	if crouching and _player.is_on_floor():
		_apply(pose, &"crouch", _clock)

	var look = 0.0
	if head_look and head != null and enabled:
		var d = to_local(mouse) - head.position
		look = -clampf(rad_to_deg(atan2(d.y, absf(d.x))), -head_look_limit, head_look_limit)
	pose[Part.HEAD][0] += look

	_update_action(delta, enabled)
	if _action != null:
		_apply(pose, _action.name, _action_time)

	var weight = minf(delta * blend_speed, 1.0)
	for i in 6:
		var node = _parts[i]
		if node == null:
			continue
		node.rotation = lerp_angle(node.rotation, _rest[i][1] - deg_to_rad(pose[i][0]), weight)
		node.position = node.position.lerp(_rest[i][0] + pose[i][1], weight)

## Picks up mouse and key driven actions.
func _update_action(delta: float, enabled: bool) -> void:
	_action_time += delta * (_action.speed if _action != null else 1.0) * animation_speed
	var wanted = &""
	var builder = get_tree().get_first_node_in_group("player_builder")
	var item: ItemData = builder.hotbar.get_item() if builder != null and builder.hotbar != null else null
	if enabled:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			wanted = item.swing_animation if item != null else &"break"
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and item != null and item.use_animation != &"":
			wanted = item.use_animation
		for key in key_animations:
			if Input.is_key_pressed(int(key)):
				wanted = StringName(key_animations[key])
	if item != null and builder.get("bow_charge") > 0.0:
		wanted = item.bow_hold_animation
	if wanted == &"" and item != null:
		wanted = item.hold_animation

	if wanted != &"":
		if _action == null or (_action.name != wanted and _action.loop):
			play_animation(wanted)
	if _action != null:
		if _action.loop and _action.name != wanted:
			_action = null
		elif not _action.loop and _action_time >= _action.duration and _action.name != wanted:
			_action = null

func _apply(pose: Array, animation_name: StringName, time: float) -> void:
	var animation: RigAnimation = _library.get(animation_name)
	if animation == null:
		return
	for track: RigTrack in animation.tracks:
		var clock = time if animation == _action else time * animation.speed * animation_speed
		var cycle = clock / maxf(animation.duration, 0.01)
		cycle = fposmod(cycle + track.phase, 1.0) if animation.loop else clampf(cycle, 0.0, 1.0)
		if track.ping_pong:
			cycle = 1.0 - absf(cycle * 2.0 - 1.0)
		var t: float = Tween.interpolate_value(0.0, 1.0, cycle, 1.0, track.transition, track.easing)
		var degrees = lerpf(track.from_degrees, track.to_degrees, t)
		var offset = track.from_offset.lerp(track.to_offset, t)
		var node = _parts[track.part]
		if track.aim_at_mouse and node != null:
			var d = to_local(get_global_mouse_position()) - node.position
			degrees += rad_to_deg(atan2(d.x, d.y))
		if track.additive:
			pose[track.part][0] += degrees
			pose[track.part][1] += offset
		else:
			pose[track.part] = [degrees, offset]

# --- Default Minecraft-like set ---

static func _track(part: int, from: float, to: float, extra: Dictionary = {}) -> RigTrack:
	var track = RigTrack.new()
	track.part = part
	track.from_degrees = from
	track.to_degrees = to
	for key in extra:
		track.set(key, extra[key])
	return track

static func _anim(animation_name: StringName, duration: float, loop: bool, tracks: Array) -> RigAnimation:
	var animation = RigAnimation.new()
	animation.name = animation_name
	animation.duration = duration
	animation.loop = loop
	animation.tracks.assign(tracks)
	return animation

static func default_animations() -> Array:
	var hold = {"ping_pong": false}
	return [
		_anim(&"idle", 3.0, true, [_track(2, -2, 3), _track(3, 2, -3)]),
		_anim(&"walk", 0.7, true, [_track(2, -35, 35, {"phase": 0.5}), _track(3, -35, 35),
				_track(4, -35, 35), _track(5, -35, 35, {"phase": 0.5})]),
		_anim(&"jump", 1.0, true, [_track(2, 25, 25), _track(3, -25, -25), _track(4, 15, 15), _track(5, -15, -15)]),
		_anim(&"fly", 2.0, true, [_track(1, -12, -12), _track(2, -10, -4), _track(3, -10, -4), _track(4, -15, -10), _track(5, -20, -15)]),
		_anim(&"crouch", 1.0, true, [
				_track(0, 0, 0, {"additive": true, "from_offset": Vector2(2, 2), "to_offset": Vector2(2, 2)}),
				_track(1, -25, -25, {"additive": true, "from_offset": Vector2(0, 1), "to_offset": Vector2(0, 1)}),
				_track(2, 15, 15, {"additive": true, "from_offset": Vector2(1, 1), "to_offset": Vector2(1, 1)}),
				_track(3, 15, 15, {"additive": true, "from_offset": Vector2(1, 1), "to_offset": Vector2(1, 1)})]),
		_anim(&"break", 0.28, true, [_track(2, -30, 35, {"aim_at_mouse": true})]),
		_anim(&"place", 0.22, false, [_track(2, -10, 25, {"aim_at_mouse": true})]),
		_anim(&"interact", 0.3, false, [_track(2, 10, 80)]),
		_anim(&"eat", 0.2, true, [_track(2, 90, 115), _track(0, -4, 6, {"additive": true})]),
		_anim(&"bow", 0.45, false, [
				_track(0, 0, -30, hold.merged({"additive": true, "to_offset": Vector2(3, 2)})),
				_track(1, 0, -40, hold), _track(2, 0, 25, hold), _track(3, 0, 25, hold)]),
		_anim(&"aim", 1.0, true, [_track(2, 0, 0, {"aim_at_mouse": true}), _track(3, -8, -8, {"aim_at_mouse": true})]),
	]
