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
		for surface in piece.mesh.get_surface_count():
			var base: StandardMaterial3D = piece.mesh.surface_get_material(surface)
			if not finishes.has(base):
				var mat := ShaderMaterial.new()
				mat.shader = preload("patina.gdshader")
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
