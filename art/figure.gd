extends Node3D

const S = preload("shapes.gd")
var arm: Node3D
var boots: Array[Node3D] = []
var recoil_axis := Vector3.ZERO
var recoil_left := 0.0
var recoil_duration := 0.0
var phase := 0.0
var trail: MeshInstance3D
var warning: MeshInstance3D
var resting_overlay: ShaderMaterial
var flash := StandardMaterial3D.new()
var parts: Array[MeshInstance3D] = []

func build() -> void:
	var sentinel := preload("sentinel.glb").instantiate()
	add_child(sentinel)
	var watcher := sentinel.get_node("Watcher")
	boots = [watcher.get_node("Left"),watcher.get_node("Right")]
	arm = watcher.get_node("Maul")
	prepare_flash()
	dress_meshes()
	trail = MeshInstance3D.new()
	arm.add_child(trail)
	arc(trail, 1.18, 1.38, -.85, .26, Color("ffd575aa"))
	trail.position.y = .04

func dress_meshes() -> void:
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

func prepare_flash() -> void:
	var shadow := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1.46, 1.03)
	shadow.mesh = plane
	shadow.position.y = .043
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("shade.gdshader")
	shadow.material_override = material
	get_parent().add_child(shadow)
	flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash.albedo_color = Color("fff3de")
	for piece in find_children("*", "MeshInstance3D", true, false):
		parts.append(piece)

func telegraph(radius: float) -> void:
	warning = MeshInstance3D.new()
	get_parent().add_child(warning)
	arc(warning, .22, radius, -PI/3, PI/3, Color("ff492b65"))
	warning.position.y = .045

func arc(node: MeshInstance3D, inner: float, outer: float, start: float, end: float, tint: Color) -> void:
	var mesh := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = tint
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, material)
	for i in 25:
		var ray := Vector3.FORWARD.rotated(Vector3.UP, lerpf(start, end, i/24.0))
		mesh.surface_add_vertex(ray * inner)
		mesh.surface_add_vertex(ray * outer)
	mesh.surface_end()
	node.mesh = mesh
	node.hide()

func cancel_swing() -> void:
	if trail:
		trail.hide()
	if warning:
		warning.hide()

# Lean the rendered sentinel around its boots without turning its attack cone.
func recoil(direction: Vector3, heavy: bool) -> void:
	recoil_axis = Vector3.UP.cross(direction) * (.39 if heavy else .21)
	recoil_duration = .36 if heavy else .22
	recoil_left = recoil_duration

func animate(dt: float, motion: Vector3, swing: float, hurt: bool, _guard: bool, stunned: bool, combo: int) -> void:
	var speed := motion.length()
	phase += speed * dt * 3
	for i in 2:
		var stride := sin(phase+i*PI)*minf(.27,speed*.14)
		boots[i].rotation.x = stride
		boots[i].position.y = .85 + maxf(0,cos(phase+i*PI)) * minf(.065,speed*.034)
	var strike := smoothstep(.62, 1.45, swing)
	var hand := -1.0 if combo == 2 else 1.0
	var attack_weight := smoothstep(0,.35,swing) - smoothstep(1.45,2,swing)
	var target_yaw := lerpf(-.25, lerpf(-1.28, 1.54, strike) * hand, attack_weight)
	arm.rotation.y = lerp_angle(arm.rotation.y,target_yaw,1-exp(-16*dt)) if stunned else target_yaw
	arm.rotation.x = sin(swing * PI) * .55 if combo == 3 and swing >= 0 else 0.0
	# Keep the raised pauldron attached while the weapon sweeps across the chest.
	var shoulder := Vector3(.29,.32,0)
	arm.position = Vector3.UP*1.07 + shoulder - arm.basis*shoulder
	trail.visible = swing >= .82 and swing <= 1.43
	trail.rotation.y = -.24 if hand > 0 else -.28
	if warning:
		warning.visible = swing >= 0 and swing < 1
		var mat: StandardMaterial3D = warning.mesh.surface_get_material(0)
		mat.albedo_color.a = .23 + .51 * clampf(swing, 0, 1)
	rotation.y = arm.rotation.y * .21
	recoil_left = maxf(0, recoil_left - dt)
	var kick := smoothstep(0, recoil_duration, recoil_left) if recoil_left > 0 else 0.0
	rotation.x = recoil_axis.x * kick - (.19*(1-kick) if stunned else 0.0)
	rotation.z = recoil_axis.z * kick
	position.y = absf(sin(phase)) * minf(.04,speed*.02)
	set_flash(hurt)

func enable_silhouette() -> void:
	resting_overlay = ShaderMaterial.new()
	resting_overlay.shader = preload("occluded.gdshader")
	for part in parts:
		part.material_overlay = resting_overlay


func set_flash(hurt: bool) -> void:
	if hurt != (parts[0].material_overlay == flash):
		for part in parts:
			part.material_overlay = flash if hurt else resting_overlay

func fall() -> void:
	cancel_swing()
	for part in parts:
		part.material_overlay = null
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "rotation:x", -PI/2, .34)
	tween.parallel().tween_property(self, "position:y", .27, .34)
	tween.tween_interval(.3)
	tween.tween_property(self, "position:y", -1.0, .45)
	tween.tween_callback(get_parent().hide)

func _exit_tree() -> void:
	for part in parts:
		if is_instance_valid(part):
			part.material_overlay = null
