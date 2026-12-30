extends "../articulated.gd"

const MODELS := {"Durgan":"DurganV2","Kael":"Human","Elyndra":"Elf","Nyssara":"DarkElf"}
const HeroPose = preload("hero_pose.gd")
const Equipment = preload("equipment.gd")
var hero := "Durgan"
var aiming := false
var stance := HeroPose.new()
var equipment := Equipment.new()
const Classic = preload("../durgan.gd")
const Driver = preload("rig.gd")

const Stride = preload("stride.gd")
var stride_style: Stride
var driver := Driver.new()
var hammer: Node3D
var shield: Node3D
var guard_weight := 0.0
var carry_weight := 0.0
var heavy := false
var flinch := 0.0

# Load on demand so the original character can still launch without the GLB.
static func create(id := "Durgan") -> Node3D:
	var path := "res://art/preview/characters/%s_Base_2K.glb" % MODELS[id]
	if ResourceLoader.exists(path):
		var scene := load(path) as PackedScene
		if scene:
			var instance := scene.instantiate() as Node3D
			var skeleton := instance.find_child("Skeleton3D",true,false) as Skeleton3D
			if skeleton and skeleton.get_bone_count()==65:
				var model := new()
				model.hero = id
				model.rig = instance
				return model
			instance.free()
	push_warning(id+" rig unavailable, loading a classic model.")
	if id == "Durgan":
		return Classic.new()
	return preload("../ranged.gd").new(id=="Elyndra")

func build() -> void:
	add_child(driver)
	driver.rotation.y = PI
	driver.add_child(rig)
	stance.bind(hero)
	stride_style = Stride.new(hero,stance.library.get_animation(HeroPose.SETS[hero][0]+"Step"))
	driver.gait = stride_style
	equipment.hero = hero
	driver.props = equipment
	driver.combat = stance
	driver.bind(rig.find_child("Skeleton3D",true,false))
	if equipment.marker:
		stance.grip_distance = absf(equipment.marker.position.y)
	var props := driver.props
	hammer = props.hammer
	shield = props.shield
	alternate = props.maul
	trail.free()
	sweep.free()
	trail = props.arc
	sweep = props.sweep
	prepare_flash()
	parts.erase(trail)
	parts.erase(sweep)
	parts.erase(equipment.second_arc)
	animate(0,Vector3.ZERO,-1,false,false,false,0)

func cancel_swing() -> void:
	super.cancel_swing()
	equipment.second_arc.hide()

func equip_secondary(enabled: bool) -> void:
	cancel_swing()
	heavy = enabled
	stance.equip_left = .22
	stance.aiming = 0
	guard_weight = 0
	animate(0,Vector3.ZERO,-1,false,false,false,0)

func animate(dt: float, motion: Vector3, swing: float, hurt: bool, guard: bool, stunned: bool, combo: int) -> void:
	clock += dt
	var pose := stance
	pose.aiming = move_toward(pose.aiming,float(aiming and not heavy),dt*8)
	pose.dodge = move_toward(pose.dodge,0,dt*8)
	flinch = move_toward(flinch,float(hurt),dt*12)
	var skeleton := driver.rig
	var steps := driver.gait
	var attacking := swing >= 0 and not stunned and not guard
	guard_weight = move_toward(guard_weight,float(guard and not attacking),dt*10)
	if attacking:
		guard_weight = minf(guard_weight,1.0-smoothstep(0,.55,swing))
	var previous_palms := pose.palms.duplicate() if guard else []
	var previous_haft := pose.haft
	var previous_center := pose.center
	var previous_shield := pose.shield
	var previous_hand := pose.guard_hand
	var previous_torso := pose.torso
	var previous_hips := pose.hips
	var interrupting := guard and pose.swing > 0
	var speed := Vector2(motion.x,motion.z).length() if not stunned else 0.0
	if speed > .01:
		direction = Vector3(-motion.x,0,-motion.z).normalized()
	stance.equip_left = 0 if attacking or guard or aiming else maxf(0,stance.equip_left-dt)
	steps.travel(speed,dt)
	var phase := fposmod(steps.cycle-.5*steps.stance+.25+(.5 if direction.z<0 else 0.0),1.0)
	pose.playback(heavy,swing if attacking else -1.0,combo,guard_weight,phase,steps.weight*smoothstep(0,.55,absf(direction.z)),steps.run)
	var bounce := steps.pelvis(clock)
	var offset := pose.hips + bounce
	# Ease the carry out of committed strikes, preserving the contact pose.
	carry_weight = move_toward(carry_weight, steps.weight, dt*9)
	var carry := carry_weight*(1.0-.82*guard_weight)
	if attacking:
		carry *= 1.0-smoothstep(0,.45,swing)+smoothstep(1.45,2.0,swing)
	var beat := TAU*(steps.cycle-.5*steps.stance)
	var load_side := cos(beat)*carry
	var stride := -sin(beat)*carry
	var forward := direction.z
	var lean := stride_style.pitch*steps.run*forward*carry-.11*flinch
	var twist := stride_style.twist*stride*forward
	var roll := -stride_style.roll*load_side-.1*direction.x*steps.run*carry
	pose.center += offset-pose.hips
	if not pose.two_hands:
		pose.guard_hand += offset-pose.hips

	# Blend shared grip targets before IK so both palms stay on the same shaft.
	if interrupting or (guard and guard_weight < 1):
		var blend := minf(1, dt*19)
		for i in 2:
			pose.palms[i] = previous_palms[i].slerp(pose.palms[i],blend)
		pose.haft = previous_haft.slerp(pose.haft, blend)
		pose.center = previous_center.lerp(pose.center, blend)
		pose.shield = previous_shield.slerp(pose.shield, blend)
		pose.guard_hand = previous_hand.lerp(pose.guard_hand, blend)
		pose.torso = previous_torso.slerp(pose.torso, blend)
		pose.hips = previous_hips.lerp(pose.hips, blend)
		offset = pose.hips + bounce
	var turn := pose.torso*Basis(Vector3.RIGHT,lean)*Basis(Vector3.UP,twist)
	skeleton.reset_bone_poses()
	var pelvis := driver.bone("Hips")
	skeleton.set_bone_pose_position(pelvis,skeleton.get_bone_rest(pelvis).origin+offset)
	# Rotate the pelvis toward the advancing leg, opposite the shoulders.
	skeleton.set_bone_pose_rotation(pelvis,Quaternion(Vector3.UP,-.55*twist)*skeleton.get_bone_rest(pelvis).basis.get_rotation_quaternion())
	var spine := driver.bone("Spine")
	driver.orient(spine,turn*skeleton.get_bone_global_rest(spine).basis)
	# Roll from the upper ribs to avoid swinging the head from the waist.
	var ribs := driver.bone("Spine2")
	var chest := skeleton.get_bone_global_pose(ribs).basis
	driver.orient(ribs,Basis(Vector3.BACK,roll)*chest)
	var head := driver.bone("Head")
	# Keep the gaze on target while the shoulders roll under it.
	var gaze := Basis(Vector3.RIGHT,lean*.6)*Basis(Vector3.BACK,roll*.16)
	driver.orient(head,gaze*skeleton.get_bone_global_rest(head).basis)
	for side in ["Left","Right"]:
		var s := 1.0 if side=="Left" else -1.0
		var foot := driver.bone(side+"Foot")
		var target := skeleton.get_bone_global_rest(foot).origin
		var foot_basis := skeleton.get_bone_global_rest(foot).basis
		var knee := Vector3(.035*s,0,1)
		target = stride_style.placement(s,target,direction)
		if hero == "Durgan" and pose.two_hands:
			var plant := pose.axe_stance*s*(1-steps.weight)
			target += Vector3(plant.x,0,plant.z)
			knee.x += plant.y
		foot_basis = Basis(Vector3.RIGHT,stride_style.foot_pitch(s,forward))*foot_basis
		target += Vector3(0,.22,-.14)*pose.dodge
		driver.solve(driver.bone(side+"UpLeg"),driver.bone(side+"Leg"),foot,target,knee)
		driver.orient(foot,foot_basis)
		# Lift the opposite clavicle as weight settles over the planted boot.
		var shoulder := driver.bone(side+"Shoulder")
		var lift := .48*roll
		var clavicle := skeleton.get_bone_global_pose(shoulder).basis
		driver.orient(shoulder,Basis(Vector3.BACK,lift)*clavicle)
	if pose.two_hands:
		fit_grips()
	for side in ["Left","Right"]:
		var s := 1.0 if side=="Left" else -1.0
		var pole: Vector3 = pose.poles[int(s>0)]
		var upper := driver.bone(side+"Arm")
		var lower := driver.bone(side+"ForeArm")
		var hand := driver.bone(side+"Hand")
		driver.solve(upper,lower,hand,pose.wrist(s),pole)
		# A shared grip can shift after the baked pose is sampled. Constrain
		# wrist flexion and re-solve around the same point on the handle.
		if pose.two_hands and hero == "Durgan":
			fit_axe_hand(upper,lower,hand,s,pole)
		elif pose.two_hands:
			for iteration in 3:
				var forearm := skeleton.get_bone_global_pose(lower).origin.direction_to(skeleton.get_bone_global_pose(hand).origin)
				var palm := pose.frame(s>0)
				var bend := palm.z.angle_to(forearm)
				if bend <= deg_to_rad(30):
					break
				var correction := Quaternion.IDENTITY.slerp(Quaternion(palm.z,forearm),1-deg_to_rad(29)/bend)
				pose.palms[int(s>0)] = Basis(correction)*palm
				driver.solve(upper,lower,hand,pose.wrist(s),pole)
		var axes := pose.frame(s>0)
		var holding := hero in ["Durgan","Nyssara"] or (s<0 if hero=="Elyndra" else heavy or s>0)
		var tension := .26 if hero=="Elyndra" else .42+.36*pose.draw
		if hero == "Kael" and not holding:
			tension = lerpf(tension,.76,carry*(1-pose.aiming))
		driver.pose_hand(side,s,axes.y,axes.z,1.0 if holding else tension,holding)
	driver.props.pose(true,guard,pose)
	set_flash(hurt)


# Constrain the index-to-pinky line to the haft while letting each fist
# roll around it. Re-solve the elbow after moving the wrist about the grip.
func fit_axe_hand(upper: int, lower: int, hand: int, s: float, pole: Vector3) -> void:
	var shaft := stance.haft.y
	for iteration in 5:
		var forearm := driver.rig.get_bone_global_pose(lower).origin.direction_to(driver.rig.get_bone_global_pose(hand).origin)
		var palm := stance.frame(s>0)
		var aim := palm.z.slerp(forearm,.45)
		var flat := aim.slide(shaft).normalized()
		if flat.is_zero_approx():
			return
		var tilt := clampf(asin(clampf(aim.dot(shaft),-1,1)),-.36,.40)
		var across := shaft*cos(tilt)-flat*sin(tilt)
		var fingers := flat*cos(tilt)+shaft*sin(tilt)
		stance.palms[int(s>0)] = Basis(across.cross(fingers),across,fingers)
		driver.solve(upper,lower,hand,stance.wrist(s),pole-fingers*1.16)

# Project the shared grip into both arms' reach before solving either elbow.
func fit_grips() -> void:
	for iteration in 4:
		var adjusted := false
		for side in ["Left","Right"]:
			var sign_x := 1.0 if side == "Left" else -1.0
			var shoulder := equipment.joint(side+"Arm").origin
			var reach := driver.rig.get_bone_rest(driver.bone(side+"ForeArm")).origin.length()
			reach += driver.rig.get_bone_rest(driver.bone(side+"Hand")).origin.length()
			var delta := stance.wrist(sign_x)-shoulder
			if delta.length() > reach-.001:
				stance.center += delta.limit_length(reach-.001)-delta
				adjusted = true
		if not adjusted:
			break

func evade(fraction: float, local_dir: Vector3) -> void:
	stance.dodge = sin(PI*fraction)
	aiming = false
	animate(0,Vector3.ZERO,-1,false,false,false,0)
	if hero == "Kael":
		var pivot := Vector3.UP*.87
		var axis := Vector3.UP.cross(local_dir).normalized()
		driver.basis = Basis(axis,TAU*fraction)*Basis(Vector3.UP,PI)
		driver.position = pivot-driver.basis*pivot-Vector3.UP*.21*sin(PI*fraction)
	else:
		driver.visible = fraction > .45
