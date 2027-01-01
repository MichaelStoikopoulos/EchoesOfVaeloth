extends SceneTree

const Goblin = preload("../art/goblin.gd")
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
	var camera: Camera3D = room.camera
	var screen := root.get_visible_rect().size
	var feet := camera.unproject_position(hero.position)
	var head := camera.unproject_position(hero.position+Vector3.UP*1.4)
	var height := (feet.y-head.y)/screen.y
	check(camera.projection == Camera3D.PROJECTION_PERSPECTIVE and height > .09 and height < .15
		and ((feet+head)/2).distance_to(screen/2) < screen.y*.05,"centered perspective framing at gameplay scale")
	var world := room.get_node("Sewers")
	var roof := world.get_node("Roof")
	var paths_open := true
	for link in Layout.LINKS:
		var a: Vector2 = Layout.ROOMS[link[0]]
		var b: Vector2 = Layout.ROOMS[link[1]]
		for patch in roof.patches:
			paths_open = paths_open and not patch.intersects(Rect2(a,b-a).abs().grow(1.65))
	check(paths_open,"roof leaves every passage open")
	var surrounded := true
	for id in Layout.ROOMS:
		var center: Vector2 = Layout.ROOMS[id]
		var corner := Vector2.ONE*(Layout.radius(id)+1.5)
		surrounded = surrounded and roof.patches.any(func(r): return r.has_point(center+corner))
	check(surrounded and roof.material_override == world.stone,"roof uses the same material as the walls and surrounds the rooms")
	check(room.enemies.size()==1 and room.enemies[0].model is Goblin and not room.has_node("Cellar") and get_nodes_in_group("vaults").is_empty(),"one goblin in the sewer without legacy scenery")
	var original := true
	for mesh in world.find_children("*","MeshInstance3D",true,false):
		if mesh == roof:
			continue
		original = original and world.meshes.values().has(mesh.mesh) and mesh.material_override == world.stone
	check(original and world.stone.albedo_texture != null and world.stone.normal_enabled,"source sewer geometry and textures inside the border")
	hero.position = Vector3(0,0,-11)
	room.focus = hero.position
	var fixed := true
	for i in 8:
		room.rotate_camera(1.0,45.0/room.yaw_degrees_per_second)
		room.simulate(1./60)
		fixed = fixed and is_equal_approx(camera.rotation_degrees.x,-53.0)
		for panel in world.find_children("*","MeshInstance3D",true,false):
			fixed = fixed and panel.visible and (panel == roof or panel.get_aabb().size.y < .2 or panel.get_aabb().size.y > 4)
	check(fixed,"camera rotation keeps all sewer walls at full height")
	var axis := InputEventJoypadMotion.new()
	axis.axis = JOY_AXIS_RIGHT_Y
	axis.device = 0
	var yaw := camera.rotation.y
	for value in [-1.0,1.0,0.0]:
		axis.axis_value = value
		Input.parse_input_event(axis.duplicate())
		Input.flush_buffered_events()
		for i in 45:
			room.simulate(1./60)
		check(is_equal_approx(camera.rotation_degrees.x,-58.0 if value < 0 else -48.0)
			and is_equal_approx(camera.rotation.y,yaw),"limited pitch with independent yaw at input "+str(value))
	hero.model.set_flash(true)
	hero.model.set_flash(false)
	check(hero.model.resting_overlay != null and hero.model.parts[0].material_overlay == hero.model.resting_overlay,"hero silhouette survives hit feedback")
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
	var mob = room.enemies[0]
	var model = mob.model
	var rig = model.body.get_node("Armature/Skeleton3D")
	check(rig.get_bone_count()==65 and model.player.current_animation=="Idle" and not mob.alert,
		"goblin waits outside aggro range")
	mob.position = Vector3.FORWARD.rotated(Vector3.UP,deg_to_rad(35))
	mob.rotation.y = PI
	mob.strike([hero])
	check(hero.hp == hero.maximum,"sidestep beyond thirty degrees avoids the claw")
	mob.position = Vector3.FORWARD*2.4
	var ran := false
	var warned := false
	for i in 130:
		await physics_frame
		room.simulate(1./60)
		ran = ran or model.player.current_animation=="Scurry"
		warned = warned or (mob.pending and model.player.current_animation=="Swipe")
		if hero.hp < hero.maximum:
			break
	check(ran and warned and hero.hp == hero.maximum-room.goblin_damage,"scurry and visible swipe windup before contact")
	var claw: Vector3 = rig.get_bone_global_pose(rig.find_bone("mixamorig_RightHandMiddle4")).origin*model.body.scale
	check(claw.z > .65 and absf(claw.x) < .15 and absf(claw.y-1.0) < .16,
		"swipe reaches forward at guard height on the damage frame")
	var idle := {"move":Vector2.ZERO,"aim":Vector2.ZERO,"attack":false}
	for i in 64:
		mob.tick(1./60,idle,[hero])
	mob.receive_strike(hero)
	mob.tick(1./60,idle,[hero])
	check(model.player.current_animation=="Flinch","goblin recoils on impact")
	mob.take_hit(mob.hp)
	check(model.player.current_animation=="Fall" and mob.collision_layer==0,
		"fall clears collision")
	for i in 105:
		await process_frame
	check(not mob.visible,"defeated goblin leaves the floor")
	quit(1 if failures else 0)
