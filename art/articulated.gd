extends "figure.gd"

var rig: Node3D
var hips: Node3D
var torso: Node3D
var head: Node3D
var right_arm: Node3D
var left_arm: Node3D
var legs: Array[Node3D]
var clock := 0.0
var gait := 0.0
var direction := Vector3.FORWARD

func assemble(scene: PackedScene) -> void:
	rig = scene.instantiate()
	add_child(rig)
	hips = rig.get_node("Hips")
	torso = hips.get_node("Torso")
	head = torso.get_node("Head")
	right_arm = torso.get_node("RightArm")
	arm = right_arm.get_node("RightForearm")
	left_arm = torso.get_node("LeftArm")
	legs = [hips.get_node("RightThigh"), hips.get_node("LeftThigh")]
	prepare_flash()
	var finishes := {}
	for piece in parts:
		piece.layers = 2
		for surface in piece.mesh.get_surface_count():
			var base: StandardMaterial3D = piece.mesh.surface_get_material(surface)
			if not finishes.has(base):
				var mat := ShaderMaterial.new()
				mat.shader = preload("patina.gdshader")
				mat.set_shader_parameter("mineral",preload("mineral.png"))
				mat.set_shader_parameter("scratches",preload("masonry/rock_albedo.jpg"))
				mat.set_shader_parameter("metal", base.metallic)
				mat.set_shader_parameter("finish", base.roughness)
				finishes[base] = mat
			piece.set_surface_override_material(surface, finishes[base])

# Solve the knee against a floor-relative ankle target. Counter-rotate each boot
# so strafing, breathing and torso twist don't drive the toe through the floor.
func step_leg(thigh: Node3D, sign_x: float, spread := .168, stride_length := .145) -> void:
	var shin: Node3D = thigh.get_child(0)
	var boot: Node3D = shin.get_child(0)
	var target := Vector3(-sign_x * spread, .10, sign_x * .055)
	target += direction * sin(phase) * sign_x * stride_length * gait
	target.y += maxf(0, cos(phase)*sign_x) * .105 * gait
	var offset := hips.transform.affine_inverse() * target - thigh.position
	var a := shin.position.length()
	var b := boot.position.length()
	var dist := clampf(offset.length(), .05, a+b-.0001)
	var bend := acos(clampf((dist*dist - a*a - b*b)/(2*a*b), -1, 1))
	var hip_angle := atan2(b*sin(bend), a+b*cos(bend))
	var aim := Basis(Quaternion(Vector3.DOWN, offset.normalized()))
	thigh.basis = aim * Basis(Vector3.RIGHT, hip_angle - atan2(-shin.position.z,-shin.position.y))
	shin.rotation.x = -bend + atan2(-shin.position.z,-shin.position.y) + atan2(boot.position.z,-boot.position.y)
	boot.basis = (hips.basis * thigh.basis * shin.basis).inverse()

const Secondary = preload("secondary.gd")
var alternate: Secondary
var primary_parts: Array[Node3D]
var single_hand := false
var rest_pose := {}
var sweep := MeshInstance3D.new()

func prepare_alternate(items: Array[Node3D], maul: bool, single: bool) -> void:
	primary_parts = items
	single_hand = single
	for joint in [right_arm, arm, left_arm, left_arm.get_node("LeftForearm")]:
		rest_pose[joint] = joint.basis
	alternate = Secondary.new(maul, single)
	torso.add_child(alternate)
	alternate.hide()
	alternate.add_child(sweep)
	arc(sweep, alternate.length*.82, alternate.length, 0, .74,
		Color("ffbb6199") if maul else Color("b4edff99"))

func equip_secondary(enabled: bool) -> void:
	cancel_swing()
	for item in primary_parts:
		item.visible = not enabled
	for joint in rest_pose:
		joint.basis = rest_pose[joint]
	alternate.visible = enabled

func cancel_swing() -> void:
	super.cancel_swing()
	sweep.hide()

# Place elbows outward and below the grip, solving in torso space.
func grip(upper: Node3D, lower: Node3D, hand: Vector3, side: float) -> void:
	var offset := hand - upper.position
	var axis := offset.normalized()
	var pole := Vector3(side,-1,.3).slide(axis).normalized()
	var a := lower.position.length()
	var b := .25 if a < .26 else .29
	var d := clampf(offset.length(), absf(a-b)+.001, a+b-.001)
	var along := (d*d+a*a-b*b)/(2*d)
	var elbow := axis*along + pole*sqrt(maxf(0,a*a-along*along))
	upper.basis = Basis(Quaternion(Vector3.DOWN,elbow.normalized()))
	lower.basis = Basis(Quaternion(Vector3.FORWARD,upper.basis.inverse()*(offset-elbow).normalized()))

func swing_alternate(swing: float, combo: int, guard := 0.0) -> void:
	var wind := smoothstep(0,.54,swing)
	var hit := smoothstep(.54,1,swing)
	var follow := smoothstep(1,1.36,swing)
	var recover := smoothstep(1.36,2,swing)
	var active := wind-recover
	var side := -1.0 if combo == 2 else 1.0
	var heavy := combo == 3
	var sweep_angle := side*(1.12*(wind-hit)-.95*(follow-recover))
	var lift := 1.19*(wind-hit)-.32*(follow-recover)
	var shoulder := right_arm.position.y
	var idle := Vector3(-.29,shoulder-.19,-.32) if single_hand else Vector3(0,shoulder-.13,-.25)
	var contact := Vector3(-.14,shoulder,-.46) if single_hand else Vector3(0,shoulder,-.31)
	alternate.position = idle.lerp(contact,active)
	alternate.position.y += .10*guard + (.1*lift if heavy else 0.0)
	var pitch := lerpf(.66,.09,active) + (lift if heavy else 0.0)
	var yaw := lerpf(.54 if single_hand else -.86,0,active) + (0.0 if heavy else sweep_angle)
	alternate.rotation = Vector3(pitch-.42*guard,yaw-.57*guard,.14*(1-active))
	var spacing := 0.0 if single_hand else .085
	grip(right_arm,arm,alternate.transform*(Vector3.BACK*spacing),-1)
	if single_hand:
		left_arm.rotation = Vector3(.15-.44*active,0,.24+.31*active)
		left_arm.get_node("LeftForearm").rotation = Vector3(-1,0,0)
	else:
		grip(left_arm,left_arm.get_node("LeftForearm"),alternate.transform*(Vector3.FORWARD*spacing),1)
	sweep.visible = swing >= .8 and swing <= 1.36
	sweep.rotation.z = -PI/2 if heavy else (PI if side < 0 else 0.0)
