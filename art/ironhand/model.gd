extends "../articulated.gd"

const MODEL := "res://art/preview/Durgan_BeardFix.glb"
const Classic = preload("../durgan.gd")
const Driver = preload("rig.gd")

var driver := Driver.new()
var hammer: Node3D
var shield: Node3D
var guard_weight := 0.0
var heavy := false

# Load on demand so the original character can still launch without the GLB.
static func create() -> Node3D:
	if ResourceLoader.exists(MODEL):
		var scene := load(MODEL) as PackedScene
		if scene:
			var instance := scene.instantiate() as Node3D
			var skeleton := instance.get_node_or_null("DurganRig/Skeleton3D") as Skeleton3D
			if skeleton and skeleton.get_bone_count()==65 and skeleton.has_node("Durgan"):
				var model := new()
				model.rig = instance
				return model
			instance.free()
	push_warning("Durgan rig unavailable, loading the classic model.")
	return Classic.new()

func build() -> void:
	add_child(driver)
	driver.rotation.y = PI
	driver.add_child(rig)
	driver.bind(rig.get_node("DurganRig/Skeleton3D"))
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
	animate(0,Vector3.ZERO,-1,false,false,false,0)

func equip_secondary(enabled: bool) -> void:
	cancel_swing()
	heavy = enabled
	guard_weight = 0
	animate(0,Vector3.ZERO,-1,false,false,false,0)

func animate(dt: float, motion: Vector3, swing: float, hurt: bool, guard: bool, stunned: bool, combo: int) -> void:
	clock += dt
	var pose := driver.combat
	var skeleton := driver.rig
	var steps := driver.gait
	var attacking := swing >= 0 and not stunned and not guard
	guard_weight = move_toward(guard_weight,float(guard and not attacking),dt*14)
	# Fighter owns the clock, including interrupted attacks and the longer finisher.
	var progress := 2.0*maxi(0,combo-1)+swing if attacking else 0.0
	pose.sample(progress,guard_weight>0 and not attacking,heavy,guard_weight)
	var speed := Vector2(motion.x,motion.z).length() if not stunned else 0.0
	if speed > .01:
		direction = Vector3(-motion.x,0,-motion.z).normalized()
	steps.travel(speed,dt)
	var bounce := steps.pelvis(clock)
	var offset := pose.hips + Vector3(bounce.x,bounce.y*.65,0)
	var turn := pose.torso*Basis(Vector3.UP,.085*steps.swing())
	var lean := .2 if stunned else .075*steps.run
	turn *= Basis(Vector3.RIGHT,lean)
	# Move both grips with the chest so locomotion doesn't pull the hands apart.
	pose.center += offset-pose.hips
	pose.guard_hand += offset-pose.hips
	skeleton.reset_bone_poses()
	var pelvis := driver.bone("Hips")
	skeleton.set_bone_pose_position(pelvis,skeleton.get_bone_rest(pelvis).origin+offset)
	var spine := driver.bone("Spine")
	driver.orient(spine,turn*skeleton.get_bone_global_rest(spine).basis)
	var head := driver.bone("Head")
	driver.orient(head,Basis(Vector3.RIGHT,lean*.6)*skeleton.get_bone_global_rest(head).basis)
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
		driver.solve(driver.bone(side+"UpLeg"),driver.bone(side+"Leg"),foot,target,Vector3(.14*s,0,1))
		driver.orient(foot,skeleton.get_bone_global_rest(foot).basis)
		driver.solve(driver.bone(side+"Arm"),driver.bone(side+"ForeArm"),driver.bone(side+"Hand"),pose.wrist(s),Vector3(s*.55,-1,-.65))
		var axes := pose.frame(s>0)
		driver.pose_hand(side,s,axes.y,axes.z,1.0,true)
	driver.props.pose(true,guard,pose)
	set_flash(hurt)
