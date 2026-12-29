extends SceneTree

const DT := 1.0/60
var failures := 0

func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ",label)
	else:
		failures += 1
		push_error(label)

func _initialize() -> void:
	run.call_deferred()

func axis(which: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = 0
	event.axis = which
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run() -> void:
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var room := current_scene
	room.set_physics_process(false)
	var source = room.get_node("LocalInput")
	var hero = room.party[1].hero
	var camera: Camera3D = room.camera
	var start := camera.rotation.y
	var center := camera.unproject_position(hero.position)
	axis(JOY_AXIS_RIGHT_X,1)
	room.rotate_camera(source.camera_input(),90.0/room.yaw_degrees_per_second)
	axis(JOY_AXIS_RIGHT_X,0)
	check(is_equal_approx(camera.rotation.y,start-PI/2),"right stick orbits a quarter turn")
	check(center.distance_to(camera.unproject_position(hero.position))<.1,"orbit holds the focal point")
	check(source.response(Vector2(.1,.1),source.camera_deadzone,1.35)==Vector2.ZERO,"camera dead zone")
	var neutral: Dictionary = source.sample(camera,hero.position)
	check(not neutral.move and not neutral.aim,"camera alone sends no movement or aim")
	var right: Dictionary = source.pad_command(Vector2.RIGHT,false,false,camera.rotation.y)
	check(Vector3(right.move.x,0,right.move.y).is_equal_approx(camera.basis.x),"screen right follows yaw")
	for i in 6:
		hero.tick(DT,right,[])
	var position: Vector3 = hero.position
	var block: Dictionary = source.pad_command(Vector2.UP,false,true,camera.rotation.y)
	for i in 20:
		hero.tick(DT,block,[])
	check(hero.blocking and hero.position.is_equal_approx(position) and hero.velocity.is_zero_approx(),"shield plants immediately from a run")
	var bumper := InputEventJoypadButton.new()
	bumper.device = 0
	bumper.button_index = JOY_BUTTON_RIGHT_SHOULDER
	bumper.pressed = true
	Input.parse_input_event(bumper)
	axis(JOY_AXIS_LEFT_X,-1)
	var turn: Dictionary = source.sample(camera,hero.position)
	bumper = bumper.duplicate()
	bumper.pressed = false
	Input.parse_input_event(bumper)
	axis(JOY_AXIS_LEFT_X,0)
	for i in 20:
		hero.tick(DT,turn,[])
	check(hero.position.is_equal_approx(position) and (-hero.basis.z).dot(-camera.basis.x)>.999,"left stick pivots the planted shield")
	check(hero.guard_time>.5,"pivoting cannot reset the perfect block window")
	hero.tick(DT,right,[])
	check(not hero.blocking and hero.velocity.length()>0,"release restores movement")
	hero.swap_weapon()
	hero.tick(DT,block,[])
	check(hero.blocking and hero.velocity.length()>0,"warhammer retains moving guard")
	var facing := camera.rotation
	for y in [-1.0,1.0]:
		axis(JOY_AXIS_RIGHT_Y,y)
		room.rotate_camera(source.camera_input(),2)
		check(camera.rotation.is_equal_approx(facing),"vertical stick input leaves camera unchanged")
	axis(JOY_AXIS_RIGHT_Y,0)
	for area in [0,1,2,3,4]:
		room.dungeon.room = area
		room.enter_room()
		var pitch := camera.rotation.x
		var valid := true
		for i in 8:
			camera.size = room.close_size if i%2 else room.default_size
			room.rotate_camera(-1.0,45.0/room.yaw_degrees_per_second)
			valid = valid and is_equal_approx(camera.rotation.x,pitch)
			room.update_cutaway()
			for wall in room.scenery.architecture.cutaway_walls:
				var inward: Vector3 = wall.get_meta("inward")
				valid = valid and wall.visible==(inward.dot(camera.basis.z)>.001)
		check(valid and room.scenery.architecture.cutaway_walls.size()>=2,"fixed pitch and wall cutaways in "+room.dungeon.NAMES[area])
	for slot in [1,2]:
		set_meta("cellar_hero",slot)
		reload_current_scene()
		await scene_changed
		room = current_scene
		room.set_physics_process(false)
		hero = room.party[1].hero
		source = room.get_node("LocalInput")
		source.ranged_weapon = true
		# Let the collision body settle onto the floor before measuring movement.
		await physics_frame
		hero.tick(DT,neutral,[])
		room.camera.rotation.y = 0
		axis(JOY_AXIS_TRIGGER_RIGHT,1)
		axis(JOY_AXIS_LEFT_Y,-1)
		var draw: Dictionary = source.sample(room.camera,hero.position)
		axis(JOY_AXIS_LEFT_Y,0)
		axis(JOY_AXIS_LEFT_X,1)
		var steer: Dictionary = source.sample(room.camera,hero.position)
		position = hero.position
		hero.tick(DT,draw,[])
		hero.tick(DT,steer,[])
		check(hero.pending and hero.position.is_equal_approx(position) and is_equal_approx(hero.strike_yaw,-PI/2),"steer while planted as "+room.HEROES[slot])
		var hud = room.get_node("HUD")
		hud.refresh(room.party,1,room.enemies,room.camera)
		check(hud.guide.visible,"guide during draw")
		for i in 35:
			hero.tick(DT,steer,[])
			if room.shots.get_child_count():
				break
		check(room.shots.get_child_count()==1 and (-room.shots.get_child(0).basis.z).dot(Vector3.RIGHT)>.999 and hero.position.is_equal_approx(position),"release follows updated aim")
		axis(JOY_AXIS_TRIGGER_RIGHT,0)
		hero.tick(DT,source.sample(room.camera,hero.position),[])
		axis(JOY_AXIS_LEFT_X,0)
		check(hero.velocity.x>0,"release trigger restores stick movement")
	quit(1 if failures else 0)
