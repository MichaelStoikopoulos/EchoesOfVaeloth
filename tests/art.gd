extends SceneTree

var failures := 0

func check(passed: bool, message: String) -> void:
	if passed:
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
	var model = room.enemies[0].model
	check(model.arm.name == "Maul" and model.boots.size() == 2, "sentinel rig has both legs and a weapon pivot")
	var shoulder := Vector3(.29,.32,0)
	var attached := true
	for frame in 121:
		model.animate(1./60,Vector3.FORWARD,frame/60.,false,false,false,1)
		var point: Vector3 = model.arm.transform*shoulder
		attached = attached and point.distance_to(Vector3(.29,1.39,0)) < .001
	check(attached,"maul stays attached from windup through recovery")
	var hud = room.get_node("HUD")
	for id in hud.PORTRAITS:
		var texture: Texture2D = hud.PORTRAITS[id]
		check(texture.get_width() == 320 and texture.get_height() == 320,id+" has a square in-engine portrait")
	for i in [2,3,4,0]:
		room.dungeon.room = i
		room.enter_room()
		await physics_frame
		await physics_frame
		var hall = room.scenery.architecture
		var layouts := {0:"Cellar",2:"Gallery",3:"Store",4:"Aqueduct"}
		var stone: StandardMaterial3D = hall.get_node("Floor").material_override
		var valid: bool = stone.albedo_texture != null and stone.normal_enabled and stone.roughness_texture != null
		for panel in ["North","West","South","East"]:
			var mesh = hall.find_child(panel,true,false)
			valid = valid and mesh != null and mesh.material_override == stone
		for index in layouts:
			valid = valid and hall.has_node(layouts[index]) == (index == i)
		check(valid and hall.cutaway_walls.size()==4, layouts[i]+" has its own sewer layout and textured wall panels")
		check(get_nodes_in_group("vaults").size()==1 and get_nodes_in_group("motes").size()==1
			and is_equal_approx(room.camera.rotation_degrees.x,-37),room.dungeon.NAMES[i]+" replaces the previous hall")
	quit(1 if failures else 0)
