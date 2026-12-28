extends Node

@export var device := 0
@export var keyboard := true
var pointer := true
var queued := false
var restart := false

func _input(event: InputEvent) -> void:
	if keyboard and event is InputEventMouse:
		pointer = true
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			queued = true
	if keyboard and event is InputEventKey and event.physical_keycode == KEY_R and event.pressed:
		restart = true
	if event is InputEventJoypadButton and event.device == device and event.button_index == JOY_BUTTON_START and event.pressed:
		restart = true

func stick(axis_x: JoyAxis, axis_y: JoyAxis) -> Vector2:
	var raw := Vector2(Input.get_joy_axis(device,axis_x),Input.get_joy_axis(device,axis_y))
	return raw.normalized() * clampf((raw.length()-.2)/.8,0,1)

func sample(camera: Camera3D, origin: Vector3) -> Dictionary:
	var move := stick(JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y)
	var aim := stick(JOY_AXIS_RIGHT_X,JOY_AXIS_RIGHT_Y)
	var attack := Input.get_joy_axis(device,JOY_AXIS_TRIGGER_RIGHT) > .4
	if aim or move or attack:
		pointer = false
	if keyboard:
		move += Vector2(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),
			int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W)))
		attack = attack or queued or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		queued = false
	move = move.limit_length().rotated(-camera.rotation.y)
	aim = aim.rotated(-camera.rotation.y)
	if keyboard and pointer:
		var mouse := get_viewport().get_mouse_position()
		var hit = Plane(Vector3.UP,origin.y).intersects_ray(camera.project_ray_origin(mouse),camera.project_ray_normal(mouse))
		if hit != null:
			aim = Vector2(hit.x-origin.x,hit.z-origin.z)
	elif not aim:
		aim = move
	return { "move": move, "aim": aim.normalized(), "attack": attack }
