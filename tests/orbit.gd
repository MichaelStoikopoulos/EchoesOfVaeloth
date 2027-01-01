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

func button(which: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 0
	event.button_index = which
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func run() -> void:
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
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
	axis(JOY_AXIS_TRIGGER_RIGHT,1)
	check(not source.sample(camera,hero.position).attack,"R2 is reserved")
	axis(JOY_AXIS_TRIGGER_RIGHT,0)
	button(JOY_BUTTON_X,true)
	check(source.sample(camera,hero.position).attack,"Square attacks in melee")
	button(JOY_BUTTON_X,false)
	axis(JOY_AXIS_LEFT_X,1)
	var right: Dictionary = source.sample(camera,hero.position)
	axis(JOY_AXIS_LEFT_X,0)
	check(Vector3(right.move.x,0,right.move.y).is_equal_approx(camera.basis.x),"screen right follows yaw")
	for i in 6:
		hero.tick(DT,right,[])
	var position: Vector3 = hero.position
	button(JOY_BUTTON_LEFT_SHOULDER,true)
	axis(JOY_AXIS_LEFT_Y,-1)
	var block: Dictionary = source.sample(camera,hero.position)
	axis(JOY_AXIS_LEFT_Y,0)
	for i in 20:
		hero.tick(DT,block,[])
	check(hero.blocking and hero.position.is_equal_approx(position) and hero.velocity.is_zero_approx(),"shield plants immediately from a run")
	axis(JOY_AXIS_LEFT_X,-1)
	var turn: Dictionary = source.sample(camera,hero.position)
	button(JOY_BUTTON_LEFT_SHOULDER,false)
	axis(JOY_AXIS_LEFT_X,0)
	for i in 20:
		hero.tick(DT,turn,[])
	check(hero.position.is_equal_approx(position) and (-hero.basis.z).dot(-camera.basis.x)>.999,"left stick pivots the planted shield")
	check(hero.guard_time>.5,"pivoting cannot reset the perfect block window")
	hero.tick(DT,right,[])
	check(not hero.blocking and hero.velocity.length()>0,"release restores movement")
	hero.swap_weapon()
	position = hero.position
	hero.tick(DT,block,[])
	for i in 16:
		hero.tick(DT,turn,[])
	check(hero.blocking and hero.velocity.is_zero_approx() and hero.position.is_equal_approx(position) and (-hero.basis.z).dot(-camera.basis.x)>.999,"warhammer plants and pivots")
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
		button(JOY_BUTTON_X,true)
		hero.tick(DT,source.sample(room.camera,hero.position),[])
		check(not hero.pending,"Square alone cannot shoot")
		button(JOY_BUTTON_RIGHT_SHOULDER,true)
		axis(JOY_AXIS_LEFT_Y,-1)
		hero.tick(DT,source.sample(room.camera,hero.position),[])
		button(JOY_BUTTON_X,false)
		position = hero.position
		var hud = room.get_node("HUD")
		for i in 45:
			hero.tick(DT,source.sample(room.camera,hero.position),[])
		hud.refresh(room.party,1,room.enemies,room.camera)
		check(hud.guide.visible and not hero.pending and hero.energy==100 and room.shots.get_child_count()==0,"R1 previews without shooting, even after held Square")
		var previous: Vector2 = hud.guide.end
		axis(JOY_AXIS_LEFT_Y,0)
		axis(JOY_AXIS_LEFT_X,1)
		hero.tick(DT,source.sample(room.camera,hero.position),[])
		hud.refresh(room.party,1,room.enemies,room.camera)
		check(previous.distance_to(hud.guide.end)>10 and hero.position.is_equal_approx(position) and is_equal_approx(hero.strike_yaw,-PI/2),"steer preview while planted as "+room.HEROES[slot])
		button(JOY_BUTTON_X,true)
		hero.tick(DT,source.sample(room.camera,hero.position),[])
		button(JOY_BUTTON_X,false)
		axis(JOY_AXIS_LEFT_X,-1)
		for i in 35:
			hero.tick(DT,source.sample(room.camera,hero.position),[])
			if room.shots.get_child_count():
				break
		check(room.shots.get_child_count()==1 and (-room.shots.get_child(0).basis.z).dot(Vector3.RIGHT)>.999 and hero.position.is_equal_approx(position),"shot follows preview at Square press")
		hud.refresh(room.party,1,room.enemies,room.camera)
		check(hud.guide.visible and hero.energy==100-hero.shot_cost(),"one resource cost and persistent guide")
		button(JOY_BUTTON_RIGHT_SHOULDER,false)
		hero.tick(DT,source.sample(room.camera,hero.position),[])
		hud.refresh(room.party,1,room.enemies,room.camera)
		axis(JOY_AXIS_LEFT_X,0)
		check(not hud.guide.visible and hero.velocity.x<0,"release R1 hides guide and restores movement")
		button(JOY_BUTTON_LEFT_SHOULDER,true)
		hero.tick(DT,source.sample(room.camera,hero.position),[])
		button(JOY_BUTTON_LEFT_SHOULDER,false)
		check(hero.evade_left>0,"L1 activates evade or blink")
	quit(1 if failures else 0)
