extends SceneTree

const Layout = preload("res://game/sewer_layout.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ",message)
	else:
		push_error(message)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var room := current_scene
	room.set_physics_process(false)
	await physics_frame
	await physics_frame
	var hero: CharacterBody3D = room.party[1].hero
	var world := room.get_node("Sewers")
	var sides: Array = world.walls
	world.cutaway(Vector3(0,0,-6),Vector3.FORWARD)
	check(sides.any(func(w): return w.panel.mesh == w.low),"arch cuts down to original stone base")
	world.cutaway(Vector3(0,0,50),Vector3.BACK)
	check(sides.all(func(w): return w.panel.mesh == w.full),"walls restore behind the camera")
	check(room.enemies.is_empty() and not room.has_node("Cellar") and get_nodes_in_group("vaults").is_empty(),"empty sewer scene")
	var original := true
	for mesh in world.find_children("*","MeshInstance3D",true,false):
		original = original and world.meshes.values().has(mesh.mesh) and mesh.material_override == world.stone
	check(original and world.stone.albedo_texture != null and world.stone.normal_enabled,"only source sewer geometry and textures")
	var visited := {1:true}
	var todo := [1]
	while not todo.is_empty():
		var id: int = todo.pop_back()
		for edge in Layout.LINKS:
			if id in edge:
				var next: int = edge[1] if id == edge[0] else edge[0]
				if not visited.has(next):
					visited[next] = true
					todo.append(next)
	check(visited.size()==Layout.ROOMS.size() and range(1,16).all(func(n): return visited.has(n)),"all numbered rooms reachable")
	for edge in Layout.LINKS:
		var clear := true
		for i in 2:
			var start := Layout.center(edge[i])
			var end := Layout.center(edge[1-i])
			hero.position = start
			hero.move_and_collide(end-start)
			clear = clear and hero.position.distance_to(end)<.01
			hero.position = (start+end)/2
			clear = clear and hero.test_move(hero.transform,Vector3.DOWN*.2)
			clear = clear and hero.test_move(hero.transform,start.direction_to(end).cross(Vector3.UP)*3)
		check(clear,"both directions, floor and side walls %s" % str(edge))
	hero.position = Vector3.ZERO
	check(hero.test_move(hero.transform,Vector3.BACK*9),"closed wall stops movement")
	var key := InputEventKey.new()
	key.pressed = true
	for code in [KEY_E,KEY_F7,KEY_TAB]:
		key.physical_keycode = code
		room.get_node("LocalInput")._input(key)
	room.simulate(1./60)
	await process_frame
	check(room == current_scene and room.get_node("HUD/Map").visible and room.get_node("HUD").result.text.is_empty(),"map opens without travel or encounter notices")
	var pad := InputEventJoypadButton.new()
	pad.pressed = true
	pad.button_index = JOY_BUTTON_BACK
	room.get_node("LocalInput")._input(pad)
	room.simulate(1./60)
	check(not room.get_node("HUD/Map").visible,"controller closes the map")
	quit(1 if failures else 0)
