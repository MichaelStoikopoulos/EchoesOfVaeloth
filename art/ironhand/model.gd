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

var driver := Driver.new()
var hammer: Node3D
var shield: Node3D
var guard_weight := 0.0
var carry_weight := 0.0
var heavy := false
var equip_left := 0.0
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
	stance.hero = hero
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
	equip_left = .22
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
	var previous_haft := pose.haft
	var previous_center := pose.center
	var previous_shield := pose.shield
	var previous_hand := pose.guard_hand
	var previous_torso := pose.torso
	var previous_hips := pose.hips
	var interrupting := guard and pose.swing > 0
	# Fighter owns the clock, including interrupted attacks and the longer finisher.
	var progress := 2.0*maxi(0,combo-1)+swing if attacking else 0.0
	pose.sample(progress,guard_weight>0 and not attacking,heavy,guard_weight)
	equip_left = 0 if attacking or guard or aiming else maxf(0,equip_left-dt)
	if equip_left > 0:
		pose.change_set(equip_left/.22)
	var speed := Vector2(motion.x,motion.z).length() if not stunned else 0.0
	if speed > .01:
		direction = Vector3(-motion.x,0,-motion.z).normalized()
	steps.travel(speed,dt)
	var bounce := steps.pelvis(clock)
	var offset := pose.hips + Vector3(bounce.x,bounce.y*.65,0)
	# Ease the carry out of committed strikes, preserving the contact pose.
	carry_weight = move_toward(carry_weight, steps.weight, dt*9)
	var carry := carry_weight*(1.0-.82*guard_weight)
	if attacking:
		carry *= 1.0-smoothstep(0,.45,swing)+smoothstep(1.45,2.0,swing)
	var beat := TAU*(steps.cycle-.5*steps.stance)
	var load_side := cos(beat)*carry
	var stride := -sin(beat)*carry
	var forward := direction.z
	var lean := .2 if stunned else .075*steps.run-.11*flinch
	var twist := (.12 if heavy else .17)*stride*forward
	var roll := -(.09 if heavy else .12)*load_side*(1.0-.25*steps.run)
	pose.center += offset-pose.hips
	pose.guard_hand += offset-pose.hips
	pose.carry(beat,carry,forward,steps.run)
	# Blend shared grip targets before IK so both palms stay on the same shaft.
	if interrupting or (guard and guard_weight < 1):
		var blend := minf(1, dt*19)
		pose.haft = previous_haft.slerp(pose.haft, blend)
		pose.center = previous_center.lerp(pose.center, blend)
		pose.shield = previous_shield.slerp(pose.shield, blend)
		pose.guard_hand = previous_hand.lerp(pose.guard_hand, blend)
		pose.torso = previous_torso.slerp(pose.torso, blend)
		pose.hips = previous_hips.lerp(pose.hips, blend)
		offset = pose.hips + Vector3(bounce.x,bounce.y*.65,0)
	var turn := pose.torso*Basis(Vector3.RIGHT,lean)*Basis(Vector3.UP,twist)
	skeleton.reset_bone_poses()
	var pelvis := driver.bone("Hips")
	skeleton.set_bone_pose_position(pelvis,skeleton.get_bone_rest(pelvis).origin+offset)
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
		var step := steps.ankle(s)
		target += Vector3(.027*s,0,.088*s)*(1-steps.weight)
		# Limit inward travel on lateral steps so the boots cannot cross.
		var path := direction*(step.z-.03*steps.weight)
		path.x = s*maxf(-.055,path.x*s)
		target += Vector3(step.x,step.y,0)+path
		target += Vector3(0,.22,-.14)*pose.dodge
		driver.solve(driver.bone(side+"UpLeg"),driver.bone(side+"Leg"),foot,target,Vector3(.14*s,0,1))
		driver.orient(foot,skeleton.get_bone_global_rest(foot).basis)
		# Lift the opposite clavicle as weight settles over the planted boot.
		var shoulder := driver.bone(side+"Shoulder")
		var lift := -.055*load_side - .025*s*carry
		var clavicle := skeleton.get_bone_global_pose(shoulder).basis
		driver.orient(shoulder,Basis(Vector3.BACK,lift)*clavicle)
	if pose.two_hands:
		fit_grips()
	for side in ["Left","Right"]:
		var s := 1.0 if side=="Left" else -1.0
		var pole := Vector3(s*.55,-1,-.65)
		if hero == "Kael" and not heavy and s < 0:
			pole = pole.lerp(Vector3(-1,.35,-.65),pose.aiming)
		driver.solve(driver.bone(side+"Arm"),driver.bone(side+"ForeArm"),driver.bone(side+"Hand"),pose.wrist(s),pole)
		var axes := pose.frame(s>0)
		var holding := hero in ["Durgan","Nyssara"] or (s<0 if hero=="Elyndra" else heavy or s>0)
		var tension := .26 if hero=="Elyndra" else .42+.36*pose.draw
		driver.pose_hand(side,s,axes.y,axes.z,1.0 if holding else tension,holding)
	driver.props.pose(true,guard,pose)
	set_flash(hurt)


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
	equip_left = 0
	animate(0,Vector3.ZERO,-1,false,false,false,0)
	if hero == "Kael":
		var pivot := Vector3.UP*.87
		var axis := Vector3.UP.cross(local_dir).normalized()
		driver.basis = Basis(axis,TAU*fraction)*Basis(Vector3.UP,PI)
		driver.position = pivot-driver.basis*pivot-Vector3.UP*.21*sin(PI*fraction)
	else:
		driver.visible = fraction > .45
