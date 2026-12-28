extends "articulated.gd"

var mage: bool
var weapon: Node3D
var strings: Array[Node3D] = []
var gem: Node3D

func _init(is_mage: bool) -> void:
	mage = is_mage

func build() -> void:
	assemble(preload("elyndra.glb") if mage else preload("kael.glb"))
	if mage:
		weapon = arm.get_node("Staff")
		gem = S.part(weapon, Vector3(0,.6,0), Vector3(.08,.14,.08),"a1faff",6,true)
	else:
		weapon = left_arm.get_node("LeftForearm/Bow")
		for i in 2:
			strings.append(S.part(weapon, Vector3.ZERO, Vector3.ONE, "dccba2"))
	prepare_alternate([weapon], false, mage)
	weapon.add_child(trail)
	trail.hide()
	animate(0,Vector3.ZERO,-1,false,false,false,0)

func animate(dt: float, motion: Vector3, swing: float, hurt: bool, _guard: bool, _stunned: bool, combo: int) -> void:
	clock += dt
	var speed := motion.length()
	if speed > .02:
		direction = motion.normalized()
	phase = fmod(phase + speed*dt*4.1, TAU)
	gait = move_toward(gait, minf(speed/3,1), dt*10)
	var stride := sin(phase)*gait
	var draw := smoothstep(0,.8,swing) - smoothstep(1,1.96,swing)
	var snap := smoothstep(.73,1,swing) - smoothstep(1,1.6,swing)
	var breath := .01*sin(clock*2.6)
	rig.scale = Vector3.ONE * (.955 if mage else 1.0)
	hips.position.y = .904 + breath - .04*absf(stride)
	hips.rotation.y = -.12*stride
	for i in 2:
		step_leg(legs[i], 1 if i == 0 else -1, .123, .23)
	torso.rotation = Vector3(.22 if hurt else -.13*gait, .19*stride + (.22 if mage else .43)*draw, -.04*stride)
	head.rotation = Vector3(.06, -torso.rotation.y, breath)
	if alternate.visible:
		var twist := smoothstep(0,.54,swing) - 1.8*smoothstep(.54,1.22,swing) + .8*smoothstep(1.22,2,swing)
		torso.rotation.y = .19*stride + twist*(-.62 if combo == 2 else .62)
		if combo == 3:
			torso.rotation.x += .27*twist
		head.rotation.y = -torso.rotation.y*.8
		swing_alternate(swing,combo)
		set_flash(hurt)
		return
	if mage:
		right_arm.rotation.x = .18 + .52*draw + .22*snap - .18*stride
		arm.rotation.x = -right_arm.rotation.x - .21 + .26*draw
		weapon.rotation.x = -.07 - .48*snap
		weapon.rotation.z = .24 - .2*draw
		gem.scale = Vector3(.08,.14,.08)*(1 + .4*draw)
		left_arm.rotation.z = .12
		left_arm.rotation.x = .1 + .85*draw + .25*stride
		left_arm.get_child(0).rotation.x = -1.09 + .65*draw
	else:
		left_arm.rotation.x = .12 + 1.39*draw + .2*stride
		left_arm.get_child(0).rotation.x = -left_arm.rotation.x - .34*(1-draw)
		weapon.rotation.x = .34*(1-draw)
		weapon.rotation.z = .24*(1-draw)
		weapon.rotation.y = -1.45*(1-draw)
		right_arm.rotation = Vector3(.16 - .2*stride - .27*draw,0,0)
		right_arm.rotation.z = -.12 - 1.04*draw
		arm.rotation = Vector3(-1.09 + 1.2*draw, -.18 - 1.0*draw, 0)
		if draw > 0:
			draw_string(draw)
		var nock := Vector3(0,0,.12)
		var fingers := weapon.to_local(arm.to_global(Vector3(0,0,-.29))) if is_inside_tree() else nock
		nock = nock.lerp(fingers, smoothstep(.24,.8,swing)-smoothstep(.95,1.08,swing))
		for i in 2:
			var tip := Vector3(0,.68 if i == 0 else -.68,.14)
			var line := tip - nock
			strings[i].position = (tip+nock)*.5
			strings[i].basis = Basis(Quaternion(Vector3.UP,line.normalized()))
			strings[i].scale = Vector3(.007,line.length(),.007)
	set_flash(hurt)

func evade(fraction: float, local_dir: Vector3) -> void:
	if mage:
		rig.visible = fraction > .45
	else:
		var pivot := Vector3.UP*.82
		var axis := Vector3.UP.cross(local_dir).normalized()
		rig.basis = Basis(axis, TAU*fraction)
		rig.position = pivot - rig.basis*pivot - Vector3.UP*.24*sin(PI*fraction)
		torso.rotation.x = -.74*sin(PI*fraction)
		head.rotation.x = -.56*sin(PI*fraction)

# Place the string hand beside the jaw, with the drawing elbow out to the side.
func draw_string(weight: float) -> void:
	var wrist := Vector3(-.07,.59,-.17)
	var offset := wrist - right_arm.position
	var direction_to_hand := offset.normalized()
	var elbow_plane := (Vector3.BACK + Vector3.LEFT).slide(direction_to_hand).normalized()
	var length := arm.position.length()
	var elbow := offset*.5 + elbow_plane*sqrt(maxf(0, length*length - offset.length_squared()*.25))
	var upper := Basis(Quaternion(Vector3.DOWN, elbow.normalized()))
	var lower := Basis(Quaternion(Vector3.FORWARD, upper.inverse()*(offset-elbow).normalized()))
	right_arm.basis = right_arm.basis.slerp(upper,weight)
	arm.basis = arm.basis.slerp(lower,weight)
