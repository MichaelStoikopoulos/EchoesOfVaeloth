extends RefCounted

const Pose = preload("combat_pose.gd")
const Shape = preload("../shapes.gd")
var handle: MeshInstance3D
var rig: Skeleton3D
var hammer: Node3D
var shield: Node3D
var maul: Node3D
var arc: MeshInstance3D
var sweep: MeshInstance3D
var palm_gap := 0.0

func socket(label: String) -> BoneAttachment3D:
	var joint := BoneAttachment3D.new()
	rig.add_child(joint)
	joint.bone_name = "mixamorig_" + label
	return joint

func setup(skeleton: Skeleton3D) -> void:
	rig = skeleton
	maul = preload("../secondary.gd").new(true,false)
	var donor := preload("../durgan.glb").instantiate()
	hammer = donor.find_child("Hammer",true,false).duplicate()
	shield = donor.find_child("Shield",true,false).duplicate()
	donor.free()
	var hand := socket("RightHand")
	hand.add_child(hammer)
	hand.add_child(maul)
	socket("LeftForeArm").add_child(shield)
	var finish := preload("../figure.gd").new()
	for prop in [hammer,shield]:
		if prop is MeshInstance3D:
			finish.parts.append(prop)
		for piece in prop.find_children("*","MeshInstance3D",true,false):
			finish.parts.append(piece)
	finish.dress_meshes()
	arc = MeshInstance3D.new()
	sweep = MeshInstance3D.new()
	hammer.add_child(arc)
	maul.add_child(sweep)
	finish.arc(arc,.71,.91,-.8,.03,Color("ffcd68be"))
	finish.arc(sweep,.85,1.04,0,.74,Color("ffbb6199"))
	finish.free()
	# The donor shield has a flat back. Add a grip to the instance.
	handle = Shape.part(shield,Vector3(0,0,.066),Vector3(.046,.18,.046),"5c3522",12)
	for end in [-.09,.09]:
		Shape.part(shield,Vector3(0,end,.01),Vector3(.045,.024,.14),"896338")

func joint(label: String) -> Transform3D:
	return rig.get_bone_global_pose(rig.find_bone("mixamorig_"+label))

func pose(armed: bool, guard: bool, pose_data: Pose) -> void:
	hammer.visible = armed and not pose_data.heavy
	shield.visible = hammer.visible
	maul.visible = pose_data.heavy
	if not armed:
		return
	arc.visible = not guard and pose_data.swing >= .78 and pose_data.swing <= 1.39
	sweep.visible = arc.visible
	arc.rotation.z = [0.0,PI,PI/2][pose_data.combo]
	sweep.rotation.z = PI/2 if pose_data.combo==2 else PI
	var hand := joint("RightHand")
	var grip := hand.origin+pose_data.offset(-1)-pose_data.haft.y*pose_data.spacing
	var weapon := maul if pose_data.heavy else hammer
	var weapon_axes := pose_data.haft*Basis(Vector3.RIGHT,PI/2)
	weapon.transform = hand.affine_inverse()*Transform3D(weapon_axes,grip)
	var left := joint("LeftHand").origin+pose_data.offset(1)
	palm_gap = left.distance_to(grip-pose_data.haft.y*pose_data.spacing)
	var mount := pose_data.shield*Basis(Vector3.UP,PI)
	shield.transform = joint("LeftForeArm").affine_inverse()*Transform3D(mount,left+pose_data.shield.z*.066)
