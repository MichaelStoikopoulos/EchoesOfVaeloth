extends Node3D

const S = preload("shapes.gd")
var arm := Node3D.new()
var boots: Array[Node3D] = []
var phase := 0.0
var shield: Node3D
var trail := MeshInstance3D.new()
var warning: MeshInstance3D
var flash := StandardMaterial3D.new()
var parts: Array[MeshInstance3D] = []

func build(foe: bool) -> void:
	var cloth := "83273b" if foe else "116570"
	var steel := "473747" if foe else "8697ac"
	var trim := "a6493b" if foe else "e5ad53"
	if foe:
		scale = Vector3(.92,1.25,.92)
	for sign_x in [-1,1]:
		boots.append(S.part(self,Vector3(sign_x*.17,.18,0),Vector3(.26,.36,.34),"332127"))
		S.part(self,Vector3(sign_x*.38,.86,0),Vector3(.33,.31,.49),steel,8)
		S.part(self,Vector3(sign_x*.38,.94,0),Vector3(.35,.07,.51),trim,8)
	S.part(self,Vector3(0,.61,0),Vector3(.78,.68,.59),cloth,8)
	S.part(self,Vector3(0,.52,0),Vector3(.81,.12,.62),"432823",8)
	S.part(self,Vector3(0,.52,-.32),Vector3(.16,.14,.05),trim)
	S.part(self,Vector3(0,1.09,0),Vector3(.54,.42,.49),"211921",8)
	for x in [-.1,.1]:
		S.part(self,Vector3(x,1.1,-.244),Vector3(.09,.048,.045),"ff3939" if foe else "ffebbc",0,true)
	if not foe:
		for x in [-.115,0,.115]:
			S.part(self,Vector3(x,.88,-.298),Vector3(.18,.5-absf(x),.22),"c56029",6)
	S.part(self,Vector3(0,1.29,0),Vector3(.62,.27,.57),steel,8)
	S.part(self,Vector3(0,1.21,0),Vector3(.66,.062,.61),trim,8)
	S.part(self,Vector3(0,1.36,0),Vector3(.08,.15,.57),trim)
	S.part(self,Vector3(0,.73,.279),Vector3(.58,.68,.08),cloth)
	add_child(arm)
	arm.position.y = .79
	S.part(arm,Vector3(.33,0,-.38),Vector3(.23,.24,.46),"533329")
	S.part(arm,Vector3(.33,0,-.78),Vector3(.09,.09,1.05),trim)
	S.part(arm,Vector3(.33,0,-1.23),Vector3(.54,.31,.29),steel)
	S.part(arm,Vector3(.33,0,-1.23),Vector3(.13,.35,.32),trim)

	if not foe:
		shield = Node3D.new()
		add_child(shield)
		for y in [0.0, .055, .11]:
			var width := .84 if y == 0 else (.73 if y < .1 else .27)
			var disk := S.part(shield, Vector3(0,0,-y), Vector3(width,.085,width),
				"21515b" if y == .055 else trim, 16)
			disk.rotation.x = PI/2
		pose_shield(false)
	flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash.albedo_color = Color("fff3de")
	for piece in find_children("*", "MeshInstance3D", true, false):
		parts.append(piece)
	arm.add_child(trail)
	arc(trail, 1.18, 1.38, -.85, .26, Color("ffd575aa"))
	trail.position.y = .04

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

func pose_shield(raised: bool) -> void:
	if not shield:
		return
	shield.position = Vector3(-.12,.91,-.61) if raised else Vector3(-.53,.67,-.29)
	shield.rotation.y = .08 if raised else .92

func cancel_swing() -> void:
	trail.hide()
	if warning:
		warning.hide()

func animate(dt: float, speed: float, swing: float, hurt: bool, guard: bool, stunned: bool, combo: int) -> void:
	phase += speed * dt * 3
	for i in 2:
		boots[i].position.z = sin(phase+i*PI)*minf(.15,speed*.06)
	pose_shield(guard)
	var strike := smoothstep(.62, 1.45, swing)
	var hand := -1.0 if combo == 2 else 1.0
	arm.rotation.y = -.25 if swing < 0 else lerpf(-1.28, 1.54, strike) * hand
	arm.rotation.x = sin(swing * PI) * .55 if combo == 3 and swing >= 0 else 0.0
	trail.visible = swing >= .82 and swing <= 1.43
	trail.rotation.y = -.24 if hand > 0 else -.28
	if warning:
		warning.visible = swing >= 0 and swing < 1
		var mat: StandardMaterial3D = warning.mesh.surface_get_material(0)
		mat.albedo_color.a = .23 + .51 * clampf(swing, 0, 1)
	rotation.y = arm.rotation.y * .21
	rotation.x = -.3 if hurt else (.48 if stunned else 0.0)
	position.y = absf(sin(phase)) * minf(.04,speed*.02)
	if hurt != (parts[0].material_overlay != null):
		for part in parts:
			part.material_overlay = flash if hurt else null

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
