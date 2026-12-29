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
var swap_requested := false
var preview := false
var compare := false
var interact := false
var restart := false
var choice := -1
var close_view := false

func _input(event: InputEvent) -> void:
	if keyboard and event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_F7:
			preview = true
		if event.physical_keycode == KEY_F8:
			compare = true
		if event.physical_keycode == KEY_E:
			interact = true
		if event.physical_keycode == KEY_Q:
			swap_requested = true
		if event.physical_keycode in [KEY_1, KEY_2, KEY_3]:
			choice = event.physical_keycode - KEY_1
	if event is InputEventJoypadButton and event.device == device and event.pressed and event.button_index == JOY_BUTTON_Y:
		choice = 3
	if event is InputEventJoypadButton and event.device == device and event.pressed and event.button_index == JOY_BUTTON_A:
		interact = true
	if event is InputEventJoypadButton and event.device == device and event.pressed and event.button_index == JOY_BUTTON_LEFT_SHOULDER:
		swap_requested = true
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

func camera_input() -> float:
	# Apply the dead zone to X alone so vertical drift cannot cause a turn.
	var x := Input.get_joy_axis(device,JOY_AXIS_RIGHT_X)
	var turn := response(Vector2(x,0),camera_deadzone,1.35).x
	if turn != 0:
		pointer = false
	if keyboard:
		turn += int(Input.is_physical_key_pressed(KEY_RIGHT))-int(Input.is_physical_key_pressed(KEY_LEFT))
	return clampf(turn,-1,1)

func pad_command(left: Vector2, trigger: bool, guard: bool, yaw: float) -> Dictionary:
	var direction := left.rotated(-yaw)
	var drawing := ranged_weapon and trigger and not guard
	return {"move": Vector2.ZERO if drawing else direction, "aim": direction.normalized(),
		"attack": trigger, "block": guard, "steer_shot": drawing, "turn": aim_sensitivity}

func sample(camera: Camera3D, origin: Vector3) -> Dictionary:
	var left := stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y,move_deadzone,move_curve)
	var trigger := Input.get_joy_axis(device,JOY_AXIS_TRIGGER_RIGHT) > .4
	var guard := Input.is_joy_button_pressed(device, JOY_BUTTON_RIGHT_SHOULDER)
	if left or trigger or guard:
		pointer = false
	var command := pad_command(left,trigger,guard,camera.rotation.y)
	if keyboard:
		command.block = guard or Input.is_physical_key_pressed(KEY_SPACE)
		var keys := Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),
			int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
		command.move = (command.move + keys.rotated(-camera.rotation.y)).limit_length()
		command.attack = trigger or queued or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		queued = false
		if pointer:
			var mouse := get_viewport().get_mouse_position()
			var height := preload("shot.gd").HEIGHT if ranged_weapon else 0.0
			var hit = Plane(Vector3.UP,origin.y+height).intersects_ray(camera.project_ray_origin(mouse),camera.project_ray_normal(mouse))
			if hit != null:
				command.aim = Vector2(hit.x-origin.x,hit.z-origin.z).normalized()
			command.turn = 1.0
		elif keys:
			command.aim = command.move.normalized()
	command.swap = swap_requested
	swap_requested = false
	return command
