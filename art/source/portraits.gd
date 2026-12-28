extends SceneTree

# Run from the project root after importing all three GLBs.
func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var room := current_scene
	room.set_physics_process(false)
	room.get_node("HUD").hide()
	room.scenery.hide()
	room.get_node("Cellar").env.environment.volumetric_fog_enabled = false
	room.get_node("Cellar").env.environment.fog_enabled = false
	for enemy in room.enemies:
		enemy.hide()
	var camera: Camera3D = room.camera
	camera.rotation_degrees = Vector3(-3,0,0)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(320,320)
	room.add_player(2,null,Vector3.ZERO,"Kael")
	room.add_player(3,null,Vector3.ZERO,"Elyndra")
	for member in room.party.values():
		member.hero.hide()
	for i in 2:
		var lamp := DirectionalLight3D.new()
		lamp.rotation_degrees = Vector3(-32,32,0) if i==0 else Vector3(-20,-146,0)
		lamp.light_color = Color("ffe4c5" if i==0 else "ffb258")
		lamp.light_energy = .84 if i==0 else 1.65
		room.add_child(lamp)
	for slot in [1,2,3]:
		var hero = room.party[slot].hero
		hero.position = Vector3.ZERO
		hero.show()
		room.get_node("Cellar").env.environment.tonemap_exposure = .68 if slot == 3 else .94
		if slot == 1:
			hero.model.shield.hide()
			hero.model.hammer.hide()
		else:
			hero.model.weapon.hide()
		hero.rotation.y = -2.87
		camera.size = [.65,.44,.42][slot-1]
		camera.position = camera.basis.z*4 + Vector3.UP*[1.13,1.614,1.537][slot-1]
		for frame in 4:
			await RenderingServer.frame_post_draw
		var path := "res://art/%s.png" % room.party[slot].hero_name.to_lower()
		root.get_texture().get_image().save_png(path)
		hero.hide()
	quit()
