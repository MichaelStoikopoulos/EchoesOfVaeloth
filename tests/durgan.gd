extends SceneTree

var failures := 0

func check(passed: bool, what: String) -> void:
	if passed:
		print("PASS ", what)
	else:
		push_error(what)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	# Exercise the original rigid fallback and its node-specific assertions.
	var classic := preload("res://main.tscn").instantiate()
	classic.classic_durgan = true
	change_scene_to_node(classic)
	await scene_changed
	var room := current_scene
	var hero = room.party[1].hero
	var model = hero.model
	room.set_physics_process(false)
	var initial: Vector3 = hero.position
	var grip: Vector3 = model.hammer.position
	var boss: Vector3 = model.shield.global_position
	check(model.parts.size() == 15 and model.hammer.get_parent() == model.arm,
		"all articulated meshes load and the hammer sits in the right hand")
	model.animate(.15, Vector3.ZERO, -1, false, true, false, 0)
	check(model.shield.global_position.z < boss.z and
		absf(model.shield.global_position.x - initial.x) < absf(boss.x - initial.x),
		"shield comes forward across the body on block")
	var contact := []
	var windups := []
	for combo in [1, 2, 3]:
		model.animate(.2, Vector3.ZERO, .55, false, false, false, combo)
		windups.append(model.hammer.to_global(Vector3.FORWARD * .82))
		model.animate(.1, Vector3.ZERO, 1, false, false, false, combo)
		contact.append(model.hammer.to_global(Vector3.FORWARD * .82))
		check(model.trail == null and model.hammer.position.is_equal_approx(grip)
			and contact.back().z < initial.z - 1.0, "grip and reach without a trail on hit %d" % combo)
	check(windups[0].x < initial.x and windups[1].x > initial.x
		and windups[2].y > contact[2].y + .5, "alternating swings and overhead finisher")
	var min_height := INF
	var max_height := -INF
	for i in 60:
		model.animate(1.0/60, Vector3.RIGHT * 3, -1, false, false, false, 0)
		var y: float = model.hips.get_node("LeftThigh/LeftShin/LeftBoot").global_position.y
		min_height = minf(min_height, y)
		max_height = maxf(max_height, y)
	check(min_height > .095 and max_height > .18 and hero.position == initial,
		"strafe lifts feet without moving the collider or sinking soles")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_Z
	key.pressed = true
	var input := room.get_node("LocalInput")
	input._input(key)
	room.set_physics_process(true)
	for i in 30:
		await physics_frame
	check(room.camera.size < room.close_size + .5, "Z toggles close view")
	var click := InputEventJoypadButton.new()
	click.device = input.device
	click.button_index = JOY_BUTTON_RIGHT_STICK
	click.pressed = true
	input._input(click)
	for i in 30:
		await physics_frame
	check(room.camera.size > room.default_size - .5, "stick click restores normal framing")
	quit(1 if failures else 0)
