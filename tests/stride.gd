extends SceneTree

const DT := 1.0/60
const Fighter = preload("../game/fighter.gd")
const Rules = preload("../game/combat_rules.gd")
var failures := 0

func check(passed: bool, label: String) -> void:
	if passed:
		print("PASS ",label)
	else:
		push_error(label)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var rates := []
	var heights := []
	var leans := []
	for id in ["Kael","Elyndra","Nyssara","Durgan"]:
		var hero := Fighter.new()
		hero.setup(false,80,5,20,1.5,.4,.14,Rules.new(),id)
		root.add_child(hero)
		var model = hero.model
		var speed: float = {"Durgan":4.6,"Kael":5.3,"Elyndra":4.7,"Nyssara":5.6}[id]
		var steps = model.stride_style
		var gear = model.equipment
		var min_height := INF
		var max_height := -INF
		var contacts := 0
		var slip := 0.0
		var previous := Vector3.ZERO
		var planted := false
		var reach := 0.0
		var spacing := 0.0
		var lean := 0.0
		var min_pump := INF
		var max_pump := -INF
		for i in 150:
			model.animate(DT,Vector3.FORWARD*speed,-1,false,false,false,0)
			if i < 30:
				continue
			var foot: Vector3 = gear.joint("LeftFoot").origin
			var now: bool = steps.foot_phase(1) < steps.stance
			if planted and now:
				slip = maxf(slip,absf(foot.z-previous.z+speed*DT))
			planted = now
			previous = foot
			if steps.landed:
				contacts += 1
			var head: Vector3 = gear.joint("Head").origin
			var hip: Vector3 = gear.joint("Hips").origin
			lean += (head.z-hip.z)/120.0
			min_height = minf(min_height,hip.y)
			max_height = maxf(max_height,hip.y)
			spacing = maxf(spacing,foot.x-gear.joint("RightFoot").origin.x)
			reach = maxf(reach,foot.y)
			var pump: float = gear.joint("RightHand").origin.z-gear.joint("LeftHand").origin.z
			min_pump = minf(min_pump,pump)
			max_pump = maxf(max_pump,pump)
		rates.append(steps.cadence)
		heights.append(max_height-min_height)
		leans.append(lean)
		var dwarf: bool = id=="Durgan"
		check(spacing > .23 and spacing < .31 if dwarf else spacing < .20 and spacing > .1,id+" stance width")
		check(slip < .006,id+" planted foot drift %.4f m" % slip)
		check(reach > (.26 if dwarf else .34) and absf(contacts-4*steps.cadence)<1,id+" heel lift and landing cadence")
		check(max_pump-min_pump>(.16 if dwarf else .28),id+" alternating arm drive")
		hero.swap_weapon()
		var gap := 0.0
		var clearance := INF
		for heading in [Vector3.LEFT,Vector3.RIGHT,Vector3.BACK]:
			for i in 60:
				model.animate(DT,heading*speed,-1,false,false,false,0)
				gap = maxf(gap,gear.palm_gap)
				clearance = minf(clearance,gear.joint("LeftFoot").origin.x-gear.joint("RightFoot").origin.x)
		check(clearance>.09 and gap<.005,id+" alternate set maintains grip and leg clearance")
		for i in 20:
			model.animate(DT,Vector3.ZERO,-1,false,false,false,0)
		check(steps.weight==0 and not steps.landed and hero.position==Vector3.ZERO,id+" settles in place")
		hero.free()
	check(rates[1]<rates[0] and rates[0]<rates[2],"mage uses longest beats and rogue the quickest")
	check(heights[1]<heights[0] and heights[2]<heights[0],"mage and rogue have less bounce than ranger")
	check(leans[1]<leans[0] and leans[0]<leans[2],"upright mage, natural ranger and forward rogue")
	quit(1 if failures else 0)
