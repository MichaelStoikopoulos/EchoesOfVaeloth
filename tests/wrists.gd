extends SceneTree

const Fighter = preload("../game/fighter.gd")
const Rules = preload("../game/combat_rules.gd")
const DT := 1.0/60
var failures := 0

func _initialize() -> void:
	run.call_deferred()

# Measure the posed bones after IK, including corrections for grip spacing.
func bend(gear) -> float:
	var peak := 0.0
	for side in ["Left","Right"]:
		var hand: Vector3 = gear.joint(side+"Hand").origin
		var forearm: Vector3 = hand-gear.joint(side+"ForeArm").origin
		var palm: Vector3 = gear.joint(side+"HandMiddle1").origin-hand
		peak = maxf(peak,rad_to_deg(forearm.angle_to(palm)))
	return peak

func check(label: String, peak: float, limit: float) -> void:
	var result := "%s peak wrist bend %.1f degrees" % [label,peak]
	if not is_finite(peak) or peak > limit:
		push_error(result)
		failures += 1
	else:
		print("PASS ",result)

func run() -> void:
	var speeds := {"Durgan":4.6,"Kael":5.3,"Elyndra":4.7,"Nyssara":5.6}
	for id in speeds:
		var hero := Fighter.new()
		hero.setup(false,80,5,20,1.5,.4,.14,Rules.new(),id)
		root.add_child(hero)
		var model = hero.model
		for slot in 2:
			if slot:
				hero.swap_weapon()
			var label := "%s set %d" % [id,slot+1]
			var peak := 0.0
			for speed in [0,1.4,speeds[id],0]:
				for i in 72:
					model.animate(DT,Vector3.FORWARD*speed,-1,false,false,false,0)
					peak = maxf(peak,bend(model.equipment))
			check(label+" locomotion",peak,42)
			model.aiming = hero.ranged
			peak = 0.0
			for combo in range(1,2 if hero.ranged else 4):
				for i in range(-10,61):
					model.animate(DT,Vector3.ZERO,i/30.0,false,false,false,combo)
					peak = maxf(peak,bend(model.equipment))
			if id == "Durgan":
				for i in 16:
					model.animate(DT,Vector3.ZERO,-1,false,true,false,0)
					peak = maxf(peak,bend(model.equipment))
			check(label+" combat",peak,52)
		hero.free()
	quit(1 if failures else 0)
