extends SceneTree

const DT := 1.0/60
const IDLE := {"move":Vector2.ZERO,"aim":Vector2.UP,"attack":false}
const Ironhand = preload("../art/ironhand/model.gd")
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
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var room := current_scene
	room.set_physics_process(false)
	var hero = room.party[1].hero
	var model := hero.model as Ironhand
	check(model!=null,"F5 loads the skinned Durgan")
	if not model:
		quit(1)
		return
	var driver := model.driver
	var props := driver.props
	check(driver.rig.get_bone_count()==65 and is_equal_approx(driver.body.mesh.get_aabb().size.y,1.4),"unit scale and 65 bones")
	check(props.hammer.get_parent().bone_name=="mixamorig_RightHand" and props.shield.get_parent().bone_name=="mixamorig_LeftForeArm","equipment sockets")
	check(is_equal_approx(hero.get_node("Body").shape.radius,.39) and is_equal_approx(hero.get_node("Body").shape.height,1.3),"original collider")
	var target = room.enemies[0]
	hero.position = Vector3.ZERO
	target.position = Vector3.FORWARD*1.35
	for i in 12:
		hero.tick(DT,IDLE,[])
	var start: Vector3 = hero.position
	var block := IDLE.duplicate()
	block.block = true
	for i in 10:
		hero.tick(DT,block,[])
	check(hero.blocking and driver.combat.block>.99 and driver.combat.shield.z.z>.99,"sustained block raises shield")
	var hit := IDLE.duplicate()
	hit.attack = true
	for heavy in [false,true]:
		if heavy:
			hero.swap_weapon()
		for combo in 3:
			for i in 60:
				if hero.recovery<=0:
					break
				hero.tick(DT,IDLE,[])
			target.hp = 200
			target.position = Vector3.FORWARD*1.35
			hero.tick(DT,hit,[target])
			var before := true
			for i in 32:
				if not hero.pending:
					break
				before = before and target.hp==200
				hero.tick(DT,IDLE,[target])
			var trail := props.sweep if heavy else props.arc
			check(before and target.hp<200 and driver.combat.combo==combo and trail.is_visible_in_tree() and driver.combat.swing>=1,"damage and trail coincide on hit %d, maul %s" % [combo+1,heavy])
	check(hero.position==start,"combat animation cannot move the fighter")
	var gap := 0.0
	for combo in [1,2,3]:
		for i in 61:
			model.animate(DT,Vector3.RIGHT*4.6,i/30.0 if i<60 else -1.0,false,false,false,combo)
			gap = maxf(gap,props.palm_gap)
	check(gap<.005,"moving maul grip error %.5f m" % gap)
	model.animate(DT,Vector3.ZERO,1,true,false,false,1)
	model.cancel_swing()
	check(not props.sweep.visible and driver.body.material_overlay!=null,"interruption and hit flash")
	hero.swap_weapon()
	for i in 28:
		hero.tick(DT,{"move":Vector2.RIGHT,"aim":Vector2.UP,"attack":false},[])
	check(hero.position.x>start.x and model.direction.x<-.95 and (-hero.basis.z).dot(Vector3.FORWARD)>.99,"strafe with independent aim")
	for i in 24:
		hero.tick(DT,{"move":Vector2.ZERO,"aim":Vector2.RIGHT,"attack":false},[])
	check(driver.rig.global_basis.z.dot(Vector3.RIGHT)>.99,"rig follows fighter aim")
	check_carry(model)
	quit(1 if failures else 0)

func check_carry(model: Ironhand) -> void:
	var driver := model.driver
	var props := driver.props
	for heavy in [false,true]:
		model.equip_secondary(heavy)
		var label := "maul" if heavy else "hammer and shield"
		for speed in [.88,4.6]:
			var low := INF
			var high := -INF
			var reach := 0.0
			var min_carry := INF
			var max_carry := -INF
			var head_sway := 0.0
			for i in 60:
				model.animate(DT,Vector3.FORWARD*speed,-1,false,false,false,0)
				var tilt := props.joint("LeftArm").origin.y-props.joint("RightArm").origin.y
				low = minf(low,tilt)
				high = maxf(high,tilt)
				head_sway = maxf(head_sway,absf(props.joint("Head").origin.x))
				for side in ["Left","Right"]:
					var actual := props.joint(side+"Hand").origin
					var target := driver.combat.wrist(1 if side=="Left" else -1)
					reach = maxf(reach,actual.distance_to(target))
				var carry := driver.combat.haft.y.z if heavy else driver.combat.center.z-driver.combat.guard_hand.z
				min_carry = minf(min_carry,carry)
				max_carry = maxf(max_carry,carry)
			check(low<-.03 and high>.03 and head_sway<.06,label+" alternates shoulder load with steady head at "+str(speed))
			check(reach<.002 and max_carry-min_carry>.12,label+" moves with both grips in reach at "+str(speed))
		model.animate(DT,Vector3.FORWARD*4.6,1,false,false,false,2)
		check(driver.combat.haft.y.dot(Vector3.BACK)>.999,label+" stays on aim through contact")
