extends SceneTree

const DT := 1.0/60
const IDLE := {"move":Vector2.ZERO,"aim":Vector2.UP,"attack":false}
var failures := 0

func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ",label)
	else:
		push_error(label)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
	await scene_changed
	for index in 4:
		if index > 0:
			var key := InputEventKey.new()
			key.physical_keycode = KEY_1 + index
			key.pressed = true
			current_scene.get_node("LocalInput")._input(key)
			current_scene.set_physics_process(true)
			await scene_changed
		var room := current_scene
		room.set_physics_process(false)
		await physics_frame
		var hero = room.party[1].hero
		var id: String = room.party[1].hero_name
		var model = hero.model
		var driver = model.driver
		var gear = model.equipment
		var height: float = driver.body.mesh.get_aabb().size.y
		check(driver.rig.get_bone_count()==65 and absf(height-[1.4,1.85,1.78,1.72][index])<.002, id+" supplied skeleton and height")
		check(driver.matte.albedo_texture != null and driver.matte.normal_texture != null, id+" embedded color and normal maps")
		var ankle: Vector3 = gear.joint("LeftFoot").origin
		var stride := 0.0
		for i in 30:
			model.animate(DT,Vector3.FORWARD*4,-1,false,false,false,0)
			stride = maxf(stride,ankle.distance_to(gear.joint("LeftFoot").origin))
		check(stride>.12 and model.position==Vector3.ZERO,id+" skeletal stride stays local")
		model.aiming = hero.ranged
		for i in 15:
			model.animate(DT,Vector3.ZERO,.8*i/14.0,false,false,false,1)
		check(gear.hammer.is_visible_in_tree() and not gear.maul.visible,id+" primary visible")
		if index==1:
			check(gear.arrow.visible and gear.strings[0].scale.y>.72,"bowstring follows drawing hand")
			model.animate(DT,Vector3.ZERO,1.1,false,false,false,1)
			check(not gear.arrow.visible and gear.strings[0].scale.y<.7,"arrow leaves and string returns")
		if index==2:
			check(gear.crystal.scale.y>.13,"staff lights during cast")
		if index==3:
			check(gear.shield.visible and not gear.second_blade.visible,"two daggers equipped")
			model.animate(DT,Vector3.ZERO,1,false,false,false,2)
			check(gear.joint("LeftHand").origin.z > gear.joint("RightHand").origin.z,"left blade leads second strike")
		hero.swap_weapon()
		check(not gear.hammer.visible and gear.maul.is_visible_in_tree(),id+" alternate visible")
		var gap := 0.0
		var finite := true
		for combo in range(1,4):
			for step in 41:
				model.animate(DT,Vector3.LEFT*3,step*.049,false,false,false,combo)
				gap = maxf(gap,gear.palm_gap)
				for bone in driver.rig.get_bone_count():
					finite = finite and driver.rig.get_bone_global_pose(bone).is_finite()
		check(finite,id+" three moving attacks have finite bone transforms")
		if index<2:
			check(gear.marker and gap<.005,id+" maximum secondary grip gap %.5f m" % gap)
		if index==3:
			check(gear.second_blade.visible and not gear.shield.visible,"two short swords equipped")
			test_rogue(room,hero)
	quit(1 if failures else 0)

func test_rogue(room: Node, hero: Node) -> void:
	var target = room.enemies[0]
	hero.position = Vector3.ZERO
	target.position = Vector3.FORWARD*1.1
	var attack := IDLE.duplicate()
	attack.attack = true
	for i in 14:
		hero.tick(DT,attack,[target])
	check(target.hp==target.maximum-room.rules.blades_damage and not hero.ranged,"paired swords deal one hit per swing")
	hero.swap_weapon()
	for i in 24:
		hero.tick(DT,IDLE,[])
	for i in 10:
		hero.tick(DT,attack,[target])
	check(target.hp==target.maximum-room.rules.blades_damage-room.dagger_damage,"dagger attack uses its own damage")
	var evade := IDLE.duplicate()
	evade.block = true
	hero.tick(DT,evade,[])
	check(hero.evade_left>0 and hero.position.z < -2 and not hero.blocking,"Shadow Step crosses a sentinel")
	for i in 14:
		hero.tick(DT,IDLE,[])
	var end: Vector3 = hero.position
	hero.tick(DT,evade,[])
	check(hero.position==end and hero.model.driver.visible,"step recovers and cannot immediately repeat")
	hero.shadow_recovery = 0
	hero.position = Vector3(7,0,0)
	hero.tick(DT,IDLE,[])
	evade.move = Vector2.RIGHT
	hero.tick(DT,evade,[])
	check(hero.position.x>7.4 and hero.position.x<7.62,"Shadow Step stops at masonry")
