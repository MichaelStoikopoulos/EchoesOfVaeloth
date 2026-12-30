extends "combat_pose.gd"

# Common skeleton space is +Z forward. Center and guard_hand are the two
# palm targets, except on long weapons where center bisects both grips.
var hero: String
var aiming := 0.0
var draw := 0.0
var release := 0.0
var grip_distance := 0.0
var two_hands := false
var dodge := 0.0
var left_attack := false

func sample(time: float, blocking: bool, secondary: bool, weight := -1.0) -> void:
	super.sample(time, blocking, secondary, weight)
	draw = smoothstep(0,.82,swing) - smoothstep(1,1.94,swing)
	release = smoothstep(.83,1,swing) - smoothstep(1,1.65,swing)
	two_hands = secondary and hero in ["Durgan","Kael"]
	spacing = grip_distance*.5 if two_hands else 0
	if hero == "Durgan":
		return
	var rogue := hero == "Nyssara"
	hips = Vector3(0,-.065 if rogue else (-.016 if hero=="Elyndra" else -.027),0)
	torso = Basis(Vector3.RIGHT,.16 if rogue else .035)
	if not secondary and not rogue:
		if hero == "Kael":
			bow()
		else:
			staff()
	else:
		blades(rogue)
	if dodge > 0:
		center = center.lerp(Vector3(-.21,1.08,.38),dodge)
		guard_hand = guard_hand.lerp(Vector3(.21,1.06,.36),dodge)
		if hero == "Kael" and not heavy:
			shield = shield.slerp(Basis(Vector3.BACK,-PI/2),dodge)
	hips.y -= .21*dodge
	torso = Basis(Vector3.RIGHT,dodge*.77)*torso

func bow() -> void:
	var lift := maxf(aiming,draw)
	var pull := draw*(1-release)
	torso = Basis(Vector3.UP,-.91*lift)
	guard_hand = Vector3(.3,1.06,.27).lerp(Vector3(.035,1.43,.625),lift)
	shield = Basis(Vector3.BACK,-.65*(1-lift)-.09)*Basis(Vector3.RIGHT,.22*(1-lift))
	center = Vector3(-.26,1.03,.22).lerp(Vector3(-.07,1.42,.335),lift)
	center += Vector3(-.045,.085,-.285)*pull - Vector3(.1,0,.065)*release
	haft = Basis(Vector3.UP,.76*lift)*Basis(Vector3.RIGHT,-.3*(1-lift))

func staff() -> void:
	var lift := maxf(aiming,draw)
	haft = Basis(Vector3.BACK,.2-.17*lift)*Basis(Vector3.RIGHT,.12+.17*lift-.6*draw+1.23*release)
	center = Vector3(-.28,1.06,.245)+Vector3(-.04,.17,.035)*lift+Vector3(.09,.05,.11)*release
	guard_hand = Vector3(.27,1.01,.22).lerp(Vector3(.14,1.36,.5),lift)
	shield = Basis(Vector3.UP,-.48)*Basis(Vector3.RIGHT,1.32-1.6*lift)
	torso = Basis(Vector3.UP,-.43*lift+.65*release)*Basis(Vector3.RIGHT,.14*release)

func blades(rogue: bool) -> void:
	var wind := smoothstep(0,.54,swing)
	var hit := smoothstep(.54,1,swing)
	var follow := smoothstep(1,1.32,swing)
	var recover := smoothstep(1.32,2,swing)
	var finish := combo == 2
	left_attack = rogue and combo == 1
	var sign_x := -1.0 if combo == 1 else 1.0
	var twist := (-.56*wind+.89*hit+.19*follow)*(1-recover)*sign_x
	torso = Basis(Vector3.UP,twist)*Basis(Vector3.RIGHT,(.16 if rogue else 0.0)+.16*draw)
	hips += Vector3(0,-.045,.07)*draw
	haft = Basis(Vector3.BACK,.76 if two_hands else .33)*Basis(Vector3.RIGHT,.67)
	shield = Basis(Vector3.BACK,-.46)*Basis(Vector3.RIGHT,.74 if rogue else 1.3)
	if rogue:
		shield = Basis(Vector3.UP,.64)*shield
		haft = Basis(Vector3.UP,-.48)*haft
	center = Vector3(-.035,1.21,.32) if two_hands else Vector3(-.28,1.04,.26)
	guard_hand = Vector3(.27,1.13,.32) if rogue else Vector3(.29,1.03,.19)
	for side in [-1,1]:
		var left: bool = side == 1
		if left and (not rogue or (not finish and not left_attack)):
			continue
		if not left and left_attack:
			continue
		var ready := shield if left else haft
		var home := guard_hand if left else center
		var prep := Basis(Vector3.UP,-1.34*sign_x)*Basis(Vector3.RIGHT,.97)
		var windup := Vector3(-.29*sign_x,1.33,.18)
		var contact := Vector3(-.085,1.21,.46)
		var end := Basis(Vector3.UP,1.02*sign_x)*Basis(Vector3.RIGHT,1.98)
		if two_hands:
			windup = Vector3(-.14*sign_x,1.39,.24)
			contact = Vector3(-.035,1.32,.414)
		if finish:
			prep = Basis(Vector3.BACK,-.32*side)*Basis(Vector3.RIGHT,-.45)
			windup = Vector3(.25*side if rogue else -.09,1.54,.19)
			end = Basis(Vector3.RIGHT,2.25)
		if rogue:
			contact = Vector3(.12*side,1.16,.495)
		var axes := ready.slerp(prep,wind).slerp(Basis(Vector3.RIGHT,PI/2),hit).slerp(end,follow).slerp(ready,recover)
		var grip := home.lerp(windup,wind).lerp(contact,hit).lerp(contact+Vector3(.09*sign_x,-.15,-.11),follow).lerp(home,recover)
		if left:
			shield = axes
			guard_hand = grip
		else:
			haft = axes
			center = grip

func change_set(weight: float) -> void:
	# Bring the incoming grip up from the hip. Never delay a committed attack.
	var dip := sin(PI*weight)
	center.y -= .15*dip
	guard_hand.y -= .13*dip
	haft = Basis(Vector3.RIGHT,.42*dip)*haft
	shield = Basis(Vector3.RIGHT,.28*dip)*shield

func frame(left: bool) -> Basis:
	return shield if left and not two_hands else haft

func offset(s: float) -> Vector3:
	var axes := frame(s>0)
	return axes.z*.108 - axes.x*(.043*s)

func wrist(s: float) -> Vector3:
	var grip := guard_hand if s>0 and not two_hands else center-haft.y*spacing*s
	return grip-offset(s)

func carry(beat: float, weight: float, forward: float, run: float) -> void:
	if hero == "Durgan":
		super.carry(beat,weight,forward,run)
		return
	var amount := weight*(1-aiming)*(1-dodge)
	var swing_arm := -sin(beat-.24)*amount*forward
	var rise := cos(beat-.3)*amount
	match hero:
		"Kael":
			if heavy:
				# Keep both hands on the hilt while the blade follows the chest.
				center += Vector3(.046*swing_arm,.032*rise,.03*swing_arm)
				haft = Basis(Vector3.UP,.23*swing_arm)*haft
			else:
				# The free hand runs opposite the left leg. The bow stays outside the knee.
				center += Vector3(.043*swing_arm,.105*run*amount+.14*swing_arm,.25*swing_arm-.09*amount)
				guard_hand += Vector3(.064*amount,-.055*amount-.06*swing_arm,-.153*swing_arm)
				haft = Basis(Vector3.RIGHT,-.58*swing_arm)*haft
				shield = Basis(Vector3.RIGHT,.28*swing_arm+.18*amount)*Basis(Vector3.BACK,.81*amount)*shield
		"Elyndra":
			# The staff stays upright while the free wrist floats behind the stride.
			center += Vector3(-.025*amount,.07*amount+.013*rise,.054*swing_arm)
			haft = Basis(Vector3.RIGHT,-.085*amount+.058*swing_arm)*haft
			guard_hand += Vector3(.035*amount,.038*rise,-.151*swing_arm-.1*amount)
			shield = Basis(Vector3.RIGHT,.23*swing_arm-.28*amount)*shield
		"Nyssara":
			# Skim the blades past the hips on alternating sides of the body.
			center += Vector3(-.04*amount,.089*swing_arm,-.13*amount+.216*swing_arm)
			guard_hand += Vector3(.055*amount,-.09*swing_arm-.07*amount,-.16*amount-.216*swing_arm)
			var rake := lerpf(.18,.47,run)*amount
			haft = Basis(Vector3.RIGHT,rake-.16*swing_arm)*haft
			shield = Basis(Vector3.RIGHT,rake+.16*swing_arm)*shield
