extends Node3D

const S = preload("shapes.gd")
const MINERAL = preload("mineral.png")

static func masonry(wall: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = preload("quay.gdshader")
	mat.set_shader_parameter("wall",wall)
	mat.set_shader_parameter("grit",MINERAL)
	mat.set_shader_parameter("rock",preload("masonry/rock_albedo.jpg"))
	if wall:
		mat.set_shader_parameter("stone",preload("masonry/texture_bricks.jpg"))
		mat.set_shader_parameter("relief",preload("masonry/texture_bricks_normal.jpg"))
		mat.set_shader_parameter("cavity",preload("masonry/texture_bricks_ao.jpg"))
	else:
		mat.set_shader_parameter("stone",preload("masonry/texture_rock_albedo.png"))
		mat.set_shader_parameter("relief",preload("masonry/texture_rock_normal.png"))
		mat.set_shader_parameter("cavity",preload("masonry/texture_rock_ao.png"))
	return mat

func build(hall, west: bool, step: int) -> void:
	rotation.y = PI/2 if west else 0
	var wall := S.part(self,Vector3(0,3,-8.33),Vector3(16.6,6,.64),"ffffff")
	wall.material_override = masonry(true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 230 if west else 628
	for x in [-4.5,0,4.5]:
		# Moss curtains under the ledge, with an open centre for the signet.
		for j in 35:
			var offset := rng.randf_range(.85,2.1)*(-1 if j%2 else 1)
			var h := rng.randf_range(.18,1.52)
			var root := Vector3(x+offset,4.12,-7.51)
			var tone := "425339" if j%2 else "293622"
			block(hall,root-Vector3.UP*h*.5,Vector3(.031,h,.04),tone)
			for k in 6:
				var leaf := root-Vector3.UP*h*k/6.0
				leaf.x += .048*(-1 if k%2 else 1)
				block(hall,leaf,Vector3(.08,.14,.044),tone,.65 if k%2 else -.65)
		for j in 25:
			var t := j/24.0
			var link := Vector3(x-2.2+4.4*t,4.1-2.2*t*(1-t),-7.29)
			block(hall,link,Vector3(.204,.063,.065),hall.DARK,atan(t-.5))
		# Three recessed gates on each side framing the main sluice.
		var opening := Node3D.new()
		add_child(opening)
		opening.position = Vector3(x,0,-7.97)
		var dark := "080e10"
		S.part(opening,Vector3(0,1.12,0),Vector3(2.85,2.28,.08),dark)
		S.part(opening,Vector3(0,2.2,0),Vector3(2.86,.08,2.86),dark,32).rotation.x = PI/2
		for i in 17:
			var a := PI*(i+.5)/17
			block(hall,Vector3(x+1.6*cos(a),2.2+1.6*sin(a),-7.83),
				Vector3(.57 if i==8 else .44,.31,.59 if i==8 else .44),hall.STONE,a)
		for side in [-1,1]:
			for i in 5:
				block(hall,Vector3(x+1.6*side,.22+.44*i,-7.83),Vector3(.46,.42,.49),hall.STONE)
		for i in range(-5,6):
			var h := 2.2+sqrt(2.05-pow(i*.26,2))
			block(hall,Vector3(x+i*.26,h*.5,-7.86),Vector3(.077,h,.11),hall.IRON)
		for y in [.6,1.9,2.6]:
			block(hall,Vector3(x,y,-7.8),Vector3(2.8,.12,.1),hall.IRON)
		if not west and x != 0 and step < 3:
			waterfall(opening,step)
		var signet := Sprite3D.new()
		signet.add_to_group("sluice_gate_marks")
		signet.texture = preload("sigils.svg")
		signet.hframes = 3
		signet.frame = int(round(x/4.5))+1
		signet.position = Vector3(x,4.56,-7.8)
		signet.pixel_size = .0052
		signet.modulate = Color("7cffdb") if signet.frame < step else Color("daa665")
		add_child(signet)
		S.part(self,Vector3(x,4.56,-7.95),Vector3(1.42,.12,1.42),"151817",32).rotation.x = PI/2
	for x in [-6.75,-2.25,2.25,6.75]:
		for i in 12:
			var w := .92 if i in [0,1,7,10] else .69
			block(hall,Vector3(x,.25+i*.5,-7.81),Vector3(w,.486,w),hall.STONE)
		if not (west and x == 6.75):
			hall.lantern(transform*Vector3(x,1.3,-7.12))
		for y in [1.32,1.68,4.25]:
			block(hall,Vector3(x,y,-7.8),Vector3(.8,.085,.8),hall.BRASS)
	for y in [4.04,5.46,5.74]:
		block(hall,Vector3(0,y,-7.86),Vector3(16,.17,.46),hall.STONE)

func block(hall, pos: Vector3, size: Vector3, tint: String, angle := 0.0) -> void:
	hall.part(transform*pos,size,tint,0,Vector3(0,rotation.y,angle))

func waterfall(parent: Node3D, step: int) -> void:
	var sheet := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.3-step*.57,1.84)
	quad.subdivide_depth = 8
	quad.subdivide_width = 16
	sheet.mesh = quad
	sheet.position = Vector3(0,.94,.27)
	var mat := ShaderMaterial.new()
	mat.shader = preload("cascade.gdshader")
	mat.set_shader_parameter("flow",MINERAL)
	sheet.material_override = mat
	parent.add_child(sheet)
	var spray := CPUParticles3D.new()
	spray.add_to_group("spray")
	spray.position = Vector3(0,.08,.56)
	spray.amount = 65
	spray.lifetime = .56
	spray.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	spray.emission_box_extents = Vector3(quad.size.x*.45,.04,.16)
	spray.initial_velocity_min = 1.1
	spray.initial_velocity_max = 2.4
	spray.direction = Vector3(0,1,.62)
	spray.spread = 32
	spray.mesh = SphereMesh.new()
	spray.scale_amount_min = .018
	spray.scale_amount_max = .06
	parent.add_child(spray)
