extends Node3D

var gait := preload("gait.gd").new()
const Props = preload("props.gd")
var props: Props
var combat := preload("combat_pose.gd").new()
var rig: Skeleton3D
var body: MeshInstance3D
var matte: StandardMaterial3D

func bind(skeleton: Skeleton3D) -> void:
	rig = skeleton
	body = rig.find_children("*","MeshInstance3D",false,false)[0]
	body.layers = 2
	matte = body.get_active_material(0).duplicate()
	matte.metallic_specular = .20
	body.material_override = matte
	if not props:
		props = Props.new()
	props.setup(rig)

func bone(label: String) -> int:
	return rig.find_bone("mixamorig_" + label)

# Work in the imported skeleton's +Z frame. Only Visual faces gameplay -Z.
func orient(i: int, desired: Basis) -> void:
	var parent := rig.get_bone_global_pose(rig.get_bone_parent(i))
	rig.set_bone_pose_rotation(i, (parent.basis.inverse()*desired).orthonormalized().get_rotation_quaternion())

func solve(a: int, b: int, c: int, goal: Vector3, pole: Vector3) -> void:
	var start := rig.get_bone_global_pose(a).origin
	var upper := rig.get_bone_global_rest(b).origin - rig.get_bone_global_rest(a).origin
	var lower := rig.get_bone_global_rest(c).origin - rig.get_bone_global_rest(b).origin
	var axis := start.direction_to(goal)
	var reach := clampf(start.distance_to(goal), absf(upper.length()-lower.length())+.0001, upper.length()+lower.length()-.0001)
	var along := (reach*reach + upper.length_squared()-lower.length_squared())/(2*reach)
	var elbow := axis*along + pole.slide(axis).normalized()*sqrt(maxf(0,upper.length_squared()-along*along))
	orient(a, Basis(Quaternion(upper.normalized(),elbow.normalized()))*rig.get_bone_global_rest(a).basis)
	orient(b, Basis(Quaternion(lower.normalized(),(axis*reach-elbow).normalized()))*rig.get_bone_global_rest(b).basis)

# Across points toward the index knuckle. Down follows the palm from the wrist.
# Deriving these axes from the rig keeps the two mirrored hands consistent.
func pose_hand(side: String, s: float, across: Vector3, down: Vector3, tension: float, holding: bool) -> void:
	var prefix := side+"Hand"
	var hand := bone(prefix)
	var knuckles := rig.get_bone_global_rest(bone(prefix+"Index1")).origin - rig.get_bone_global_rest(bone(prefix+"Pinky1")).origin
	var fingers := rig.get_bone_global_rest(bone(prefix+"Middle1")).origin - rig.get_bone_global_rest(hand).origin
	var source := Basis(knuckles.normalized(),fingers.normalized(),knuckles.cross(fingers).normalized()).orthonormalized()
	var target := Basis(across,down,across.cross(down))
	orient(hand,target*source.inverse()*rig.get_bone_global_rest(hand).basis)
	var names := ["Index","Middle","Ring","Pinky"]
	for digit in 4:
		var curl := Vector3(1.34,1.55,.88)*(tension+.052*(digit-1))
		if holding:
			curl = Vector3(1.19,.86,.62)+Vector3(.024,.012,.02)*digit
		for n in 3:
			var i := bone(prefix+names[digit]+str(n+1))
			orient(i,Basis(across,-s*curl[n])*rig.get_bone_global_pose(i).basis)

	# Oppose the thumb across the palm independently of finger flexion.
	var inward := -s*target.z
	var open := [Vector3(.60,.78,.23),Vector3(.34,.91,.20),Vector3(.10,.99,.10)]
	var closed := [Vector3(.43,.34,.84),Vector3(-.12,.52,.85),Vector3(-.58,.81,.06)]
	for n in 3:
		var i := bone(prefix+"Thumb"+str(n+1))
		var tip := bone(prefix+"Thumb"+str(n+2))
		var local: Vector3 = open[n].lerp(closed[n],tension)
		if not holding:
			local.z *= 1.0-.36*gait.run
		var aim := across*local.x + down*local.y + inward*local.z
		var current := rig.get_bone_global_pose(i)
		var axis := current.origin.direction_to(rig.get_bone_global_pose(tip).origin)
		orient(i,Basis(Quaternion(axis,aim.normalized()))*current.basis)
