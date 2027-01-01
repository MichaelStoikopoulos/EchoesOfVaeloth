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
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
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
	check(driver.rig.get_bone_count()==65 and absf(driver.body.mesh.get_aabb().size.y-1.4)<.001,"unit scale and 65 bones")
	check(props.hammer.get_parent().bone_name=="mixamorig_RightHand" and props.shield.get_parent().bone_name=="mixamorig_LeftForeArm","equipment sockets")
	check(is_equal_approx(hero.get_node("Body").shape.radius,.39) and is_equal_approx(hero.get_node("Body").shape.height,1.3),"original collider")
	var target = room.enemies[0]
	hero.position = Vector3.ZERO
	target.position = Vector3.FORWARD*1.35
	for i in 12:
		hero.tick(DT,IDLE,[])
	var start: Vector3 = hero.position
	var shield_center := (props.joint("LeftForeArm")*props.shield.transform).origin
	check(driver.combat.shield.z.x > .95 and shield_center.y < .8
		and shield_center.x > .25 and shield_center.z < .25,
		"unraised shield faces outward beside the left hip")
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
			check(before and target.hp<200 and driver.combat.combo==combo%2 and trail == null and driver.combat.swing>=1,"damage without a slash trail on hit %d, axe %s" % [combo+1,heavy])
	check(hero.position==start,"combat animation cannot move the fighter")
	var gap := 0.0
	for combo in [1,2,3]:
		for i in 61:
			model.animate(DT,Vector3.RIGHT*4.6,i/30.0 if i<60 else -1.0,false,false,false,combo)
			gap = maxf(gap,props.palm_gap)
	check(gap<.005,"moving axe grip error %.5f m" % gap)
	model.animate(DT,Vector3.ZERO,1,true,false,false,1)
	model.cancel_swing()
	check(driver.body.material_overlay!=null,"hit flash survives interruption")
	hero.swap_weapon()
	for i in 28:
		hero.tick(DT,{"move":Vector2.RIGHT,"aim":Vector2.UP,"attack":false},[])
	check(hero.position.x>start.x and model.direction.x<-.95 and (-hero.basis.z).dot(Vector3.FORWARD)>.99,"strafe with independent aim")
	for i in 24:
		hero.tick(DT,{"move":Vector2.ZERO,"aim":Vector2.RIGHT,"attack":false},[])
	check(driver.rig.global_basis.z.dot(Vector3.RIGHT)>.99,"rig follows fighter aim")
	check_carry(model)
	check_axe(model)
	quit(1 if failures else 0)

func check_carry(model: Ironhand) -> void:
	var driver := model.driver
	var props := driver.props
	for heavy in [false,true]:
		model.equip_secondary(heavy)
		var label := "axe" if heavy else "hammer and shield"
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

# Measure the mounted mesh in skeleton space. A perfect grip-marker match
# alone cannot detect an open fist or an axe striking with its flat.
func check_axe(model: Ironhand) -> void:
	var gear := model.equipment
	var alignment := 1.0
	for combo in [1,2,3]:
		var previous := Vector3.ZERO
		var leading := 1.0
		var lowest := INF
		for i in range(-18,61):
			model.animate(DT,Vector3.ZERO,i/30.0,false,false,false,combo)
			var axe := gear.joint("RightHand")*gear.maul.transform
			var head := axe*Vector3(0,.79,0)
			if i in range(25,36):
				var travel := (head-previous).slide(axe.basis.y).normalized()
				leading = minf(leading,-axe.basis.x.dot(travel))
			previous = head
			if i in range(39,46):
				lowest = minf(lowest,head.y)
			for side in ["Left","Right"]:
				var knuckles := gear.joint(side+"HandIndex1").origin-gear.joint(side+"HandPinky1").origin
				alignment = minf(alignment,knuckles.normalized().dot(axe.basis.y))
		check(leading>.94,"axe edge leads through contact on cut %d" % combo)
		check(lowest<.37 and lowest>.05,"axe follows through low on cut %d" % combo)
	check(alignment>.9,"both fists follow the axe shaft through all three cuts")
