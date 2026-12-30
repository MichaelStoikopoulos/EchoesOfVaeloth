extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(320,320)
	var camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	root.add_child(camera)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("2d2027")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("ecc7ab")
	env.environment.ambient_light_energy = .42
	root.add_child(env)
	for i in 3:
		var light = DirectionalLight3D.new()
		root.add_child(light)
		light.rotation_degrees = [Vector3(-32,40,0),Vector3(-16,-130,0),Vector3(10,-36,0)][i]
		light.light_energy = [1.45,2.4,.42][i]
		light.light_color = [Color("ffe1ad"),Color("eaa55a"),Color("aecaff")][i]
	for name in ["DurganV2","Human","Elf","DarkElf"]:
		var body = load("res://art/preview/characters/"+name+"_Base_2K.glb").instantiate()
		root.add_child(body)
		var sk = body.find_child("Skeleton3D",true,false)
		var center = sk.get_bone_global_rest(sk.find_bone("mixamorig_Head")).origin+Vector3.UP*.054
		camera.size = .47 if name == "DurganV2" else .39
		camera.position = center+Vector3(.66,.09,2)
		camera.look_at(center)
		for frame in 3:
			await RenderingServer.frame_post_draw
		var result = root.get_texture().get_image().save_png("res://art/portraits/"+name+".png")
		if result != OK:
			push_error("Portrait export failed for "+name)
			quit(1)
			return
		body.free()
	quit()
