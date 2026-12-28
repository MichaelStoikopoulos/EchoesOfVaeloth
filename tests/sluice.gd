extends SceneTree

var failures := 0

func check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ",message)
	else:
		push_error(message)
		failures += 1

func press(code: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	current_scene.get_node("LocalInput")._input(event)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	press(KEY_F8)
	await physics_frame
	await physics_frame
	check(current_scene.get_node("Cellar").paving.visible and not current_scene.benchmark, "comparison scoped to Sluice")
	press(KEY_F7)
	await scene_changed
	await physics_frame
	await physics_frame
	var room := current_scene
	var hero = room.party[1].hero
	var shell = room.get_node("Cellar")
	var hint = room.get_node("HUD").hint
	check(room.benchmark and room.dungeon.actions().size() == 3 and room.enemies.is_empty(), "F7 launches puzzle preview")
	check(hint.visible and hint.text.contains("FPS") and not shell.paving.visible, "performance panel and detailed paving")
	check(get_nodes_in_group("sluice_plates").size() == 3, "three visible symbol meshes")
	check(room.scenery.find_children("*","MultiMeshInstance3D",true,false).size() > 0, "batched room props")
	check(get_nodes_in_group("sluice_gate_marks").size() == 6, "six marked vaulted gates")
	check(room.scenery.find_children("*","CPUParticles3D",true,false).size() == 2, "both races receive water")
	check(shell.env.environment.fog_enabled and not shell.sides[0].visible, "Sluice replaces the cellar walls and lighting")
	check(is_equal_approx(room.camera.rotation_degrees.x,-30), "wide camera shows the gates")
	hero.position = room.dungeon.PLATES[0]
	press(KEY_E)
	await physics_frame
	await physics_frame
	check(room.dungeon.step == 1, "plate operates with detailed art")
	var position: Vector3 = hero.position
	press(KEY_F8)
	await physics_frame
	await physics_frame
	check(shell.paving.visible and hint.text.contains("Original") and room.dungeon.step == 1, "baseline keeps puzzle state")
	press(KEY_F8)
	await physics_frame
	await physics_frame
	check(not shell.paving.visible and room.dungeon.step == 1 and hero.position.distance_to(position)<.02, "return to detail without moving")
	for i in [1,2]:
		hero.position = room.dungeon.PLATES[i]
		press(KEY_E)
		await physics_frame
		await physics_frame
	check(room.dungeon.solved() and room.scenery.find_children("*","CPUParticles3D",true,false).is_empty(), "solving stops both cascades")
	press(KEY_R)
	await scene_changed
	check(current_scene.get_node("Cellar").paving.visible and not current_scene.dungeon.crank and current_scene.enemies.size()==3, "restart restores ordinary campaign")
	quit(1 if failures else 0)
