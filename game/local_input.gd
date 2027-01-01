extends Node

@export var device := 0
@export var keyboard := true
@export_range(0.0, 0.8) var move_deadzone := 0.17
@export_range(0.0, 0.8) var camera_deadzone := 0.23
@export_range(0.5, 2.0) var move_curve := 1.25
@export_range(0.5, 2.0) var aim_sensitivity := 1.0
var ranged_weapon := false
var pointer := true
var queued := false
var square_queued := false
var swap_trigger_down := false
var wait_for_release := false
var swap_requested := false
var preview := false
var compare := false
var interact := false
var restart := false
const CYCLE := 99
var choice := -1
var close_view := false
var map_open := false

func _input(event: InputEvent) -> void:
	if keyboard and event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_TAB:
			map_open = not map_open
		if event.physical_keycode == KEY_F7:
			preview = true
		if event.physical_keycode == KEY_F8:
			compare = true
		if event.physical_keycode == KEY_E:
			interact = true
		if event.physical_keycode == KEY_Q:
			swap_requested = true
		if event.physical_keycode in [KEY_1, KEY_2, KEY_3, KEY_4]:
			choice = event.physical_keycode - KEY_1
	if event is InputEventJoypadButton and event.device == device and event.pressed and event.button_index == JOY_BUTTON_BACK:
		map_open = not map_open
	if event is InputEventJoypadButton and event.device == device and event.pressed and event.button_index == JOY_BUTTON_Y:
		choice = CYCLE
	if event is InputEventJoypadButton and event.device == device and event.pressed and event.button_index == JOY_BUTTON_A:
		interact = true
	if event is InputEventJoypadMotion and event.device == device and event.axis == JOY_AXIS_TRIGGER_LEFT:
		# Hysteresis keeps one squeeze from queuing multiple swaps.
		if event.axis_value >= .55 and not swap_trigger_down:
			swap_trigger_down = true
			swap_requested = true
		elif event.axis_value <= .25:
			swap_trigger_down = false
	if event is InputEventJoypadButton and event.device == device and event.pressed and event.button_index == JOY_BUTTON_X:
		square_queued = true
	if keyboard and event is InputEventKey and event.physical_keycode == KEY_Z and event.pressed and not event.echo:
		close_view = not close_view
	if event is InputEventJoypadButton and event.device == device and event.button_index == JOY_BUTTON_RIGHT_STICK and event.pressed:
		close_view = not close_view
	if keyboard and event is InputEventMouse:
		pointer = true
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			queued = true
	if keyboard and event is InputEventKey and event.physical_keycode == KEY_R and event.pressed:
		restart = true
	if event is InputEventJoypadButton and event.device == device and event.button_index == JOY_BUTTON_START and event.pressed:
		restart = true

func response(raw: Vector2, deadzone: float, curve: float) -> Vector2:
	var strength := clampf((raw.length() - deadzone) / (1.0 - deadzone), 0, 1)
	return raw.normalized() * pow(strength, curve)

func stick(axis_x: JoyAxis, axis_y: JoyAxis, deadzone: float, curve := 1.0) -> Vector2:
	var raw := Vector2(Input.get_joy_axis(device,axis_x),Input.get_joy_axis(device,axis_y))
	return response(raw, deadzone, curve)

func tilt_input() -> float:
	var y := Input.get_joy_axis(device,JOY_AXIS_RIGHT_Y)
	var pitch := response(Vector2(0,y),camera_deadzone,1.35).y
	if pitch:
		pointer = false
	if keyboard:
		pitch += int(Input.is_physical_key_pressed(KEY_DOWN))-int(Input.is_physical_key_pressed(KEY_UP))
	return clampf(pitch,-1,1)

func camera_input() -> float:
	# Apply the dead zone to X alone so vertical drift cannot cause a turn.
	var x := Input.get_joy_axis(device,JOY_AXIS_RIGHT_X)
	var turn := response(Vector2(x,0),camera_deadzone,1.35).x
	if turn != 0:
		pointer = false
	if keyboard:
		turn += int(Input.is_physical_key_pressed(KEY_RIGHT))-int(Input.is_physical_key_pressed(KEY_LEFT))
	return clampf(turn,-1,1)

func sample(camera: Camera3D, origin: Vector3) -> Dictionary:
	var left := stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y,move_deadzone,move_curve)
	var attack := square_queued or Input.is_joy_button_pressed(device,JOY_BUTTON_X)
	var guard := Input.is_joy_button_pressed(device,JOY_BUTTON_LEFT_SHOULDER)
	var prepare := Input.is_joy_button_pressed(device,JOY_BUTTON_RIGHT_SHOULDER)
	square_queued = false
	if left or attack or guard or prepare:
		pointer = false
	var move := left
	if keyboard:
		move += Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),
			int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
		guard = guard or Input.is_physical_key_pressed(KEY_SPACE)
		prepare = prepare or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
		attack = attack or queued or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		queued = false
	move = move.limit_length().rotated(-camera.rotation.y)
	var aim := move.normalized()
	if keyboard and pointer:
		var mouse := get_viewport().get_mouse_position()
		var height := preload("shot.gd").HEIGHT if ranged_weapon else 0.0
		var hit = Plane(Vector3.UP,origin.y+height).intersects_ray(camera.project_ray_origin(mouse),camera.project_ray_normal(mouse))
		if hit != null:
			aim = Vector2(hit.x-origin.x,hit.z-origin.z).normalized()
	var fire_mode := ranged_weapon and prepare and not guard
	# Holding attack before entering fire mode must not spend a shot.
	if not attack:
		wait_for_release = false
	elif not fire_mode:
		wait_for_release = true
	if ranged_weapon:
		attack = attack and fire_mode and not wait_for_release
	var swap := swap_requested
	swap_requested = false
	return {"move": Vector2.ZERO if fire_mode else move, "aim": aim, "fire_mode": fire_mode,
		"attack": attack, "block": guard, "swap": swap, "turn": 1.0 if keyboard and pointer else aim_sensitivity}

func rumble(weak: float, strong: float, seconds: float) -> void:
	if not pointer and device in Input.get_connected_joypads():
		Input.start_joy_vibration(device, weak, strong, seconds)
