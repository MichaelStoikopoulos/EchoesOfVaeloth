extends Node3D

const D = preload("../game/dungeon.gd")
const Bulkhead = preload("bulkhead.gd")
const MINERAL = preload("mineral.png")
const BRASS := "c38c46"
const DARK := "373838"
const IRON := "555552"
const STONE := "666868"
const LIT := "71ffda"
const FIRE := "ffcf75"
var cutaway_walls: Array[Node3D] = []
var materials := {}
var batches := {}
var rotor: Node3D
var spinning := false

# Batch repeated masonry, bars and rivets by material, mesh and moving parent.
func part(pos: Vector3, size: Vector3, color: String, sides := 0, rotation := Vector3.ZERO, moving := false) -> void:
	var key := [color,sides,moving]
	if not batches.has(key):
		batches[key] = []
	batches[key].append(Transform3D(Basis.from_euler(rotation).scaled_local(size),pos))

func finish() -> void:
	for key in batches:
		var instances := MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		if key[1]:
			var cylinder := CylinderMesh.new()
			cylinder.radial_segments = key[1]
			cylinder.rings = 0
			cylinder.height = 1
			instances.mesh = cylinder
		else:
			instances.mesh = BoxMesh.new()
		instances.instance_count = batches[key].size()
		for i in instances.instance_count:
			instances.set_instance_transform(i,batches[key][i])
		var group := MultiMeshInstance3D.new()
		group.multimesh = instances
		group.material_override = material(key[0])
		(rotor if key[2] else self).add_child(group)
	batches.clear()

# Flush batches per wall so panels, trim and lamps disappear together.
# Colliders live in Cellar and remain active at every camera angle.
func finish_wall(wall: Node3D) -> void:
	finish()
	var group := Node3D.new()
	var pieces := get_children().slice(wall.get_index())
	add_child(group)
	for piece in pieces:
		piece.reparent(group,false)
	group.set_meta("inward",wall.basis.z)
	cutaway_walls.append(group)
	group.visible = wall.basis.z.dot(Vector3(1,0,1))>0

func cutaway(direction: Vector3) -> void:
	for wall in cutaway_walls:
		var inward: Vector3 = wall.get_meta("inward")
		wall.visible = inward.dot(direction) > .001

func material(color: String) -> Material:
	if not materials.has(color):
		if color == FIRE or color == LIT:
			var glow := StandardMaterial3D.new()
			glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			glow.albedo_color = Color(color)
			glow.emission_enabled = true
			glow.emission = Color(color)
			glow.emission_energy_multiplier = 3.2
			materials[color] = glow
		else:
			var mat := ShaderMaterial.new()
			var wood := color in ["613c29","704a34","664b34","533923","634130"]
			if wood or color in [STONE,"434442","434635"]:
				mat.shader = preload("reclaimed.gdshader")
				mat.set_shader_parameter("strata",preload("masonry/rock_albedo.jpg"))
				mat.set_shader_parameter("timber",wood)
			else:
				mat.shader = preload("patina_metal.gdshader")
			mat.set_shader_parameter("tint",Color(color))
			mat.set_shader_parameter("mineral",MINERAL)
			materials[color] = mat
	return materials[color]

func surface(pos: Vector3, width: float, length: float, water := false) -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(width,length)
	var piece := MeshInstance3D.new()
	piece.mesh = plane
	piece.position = pos
	var mat: ShaderMaterial
	if water:
		mat = ShaderMaterial.new()
		mat.shader = preload("sluice_water.gdshader")
		mat.set_shader_parameter("mineral",MINERAL)
		mat.set_shader_parameter("cistern",width > 20)
	else:
		mat = Bulkhead.masonry(false)
	piece.material_override = mat
	add_child(piece)

func lantern(base: Vector3) -> OmniLight3D:
	part(base+Vector3.UP*.17,Vector3(.53,.34,.53),STONE,8)
	part(base+Vector3.UP*.55,Vector3(.23,.53,.23),DARK,8)
	for y in [.36,.72,1.21]:
		part(base+Vector3.UP*y,Vector3(.42,.08,.42),BRASS,8)
	part(base+Vector3.UP*.96,Vector3(.256,.42,.256),FIRE,8)
	for i in 6:
		var a := TAU*i/6
		part(base+Vector3(.15*cos(a),.97,.15*sin(a)),Vector3(.032,.5,.032),DARK)
	part(base+Vector3.UP*1.3,Vector3(.24,.14,.24),DARK,8)
	part(base+Vector3.UP*1.41,Vector3(.095,.12,.095),BRASS,8)
	var light := OmniLight3D.new()
	light.position = base + Vector3.UP*1.05
	light.light_color = Color("ff9f4f")
	light.light_energy = 4.5
	light.omni_range = 3.9
	add_child(light)
	var halo := MeshInstance3D.new()
	halo.mesh = QuadMesh.new()
	halo.position = light.position
	halo.scale = Vector3.ONE*2.35
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var haze := ShaderMaterial.new()
	haze.shader = preload("lamplight.gdshader")
	halo.material_override = haze
	add_child(halo)
	return light


func perimeter() -> void:
	# Dark lower cistern beyond the cutaway walls.
	surface(Vector3(0,-1.34,0),58,58,true)
	for axis in [Vector3.RIGHT,Vector3.BACK,Vector3.LEFT,Vector3.FORWARD]:
		for i in 16:
			var base: Vector3 = axis*7.84 + axis.rotated(Vector3.UP,PI/2)*(i-7.5)
			part(base-Vector3.UP*.8,Vector3(.96,1.63,.96),DARK)
			part(base+Vector3.UP*.04,Vector3(.98,.19,.98),STONE)
			if i%3 == 0:
				part(base+Vector3.UP*.28,Vector3(.24,.68,.24),IRON,10)
				part(base+Vector3.UP*.51,Vector3(.27,.07,.27),BRASS,10)

func character_light() -> void:
	# Keep drifting dust above the combat plane.
	var dust := CPUParticles3D.new()
	dust.add_to_group("motes")
	dust.amount = 106
	dust.lifetime = 9
	dust.preprocess = 9
	dust.position = Vector3(0,3,-2)
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(4,2,4)
	dust.gravity = Vector3(.012,-.066,.018)
	dust.direction = Vector3.LEFT
	dust.spread = 65
	dust.initial_velocity_max = .24
	var speck := SphereMesh.new()
	speck.radial_segments = 5
	speck.rings = 2
	dust.mesh = speck
	dust.scale_amount_min = .008
	dust.scale_amount_max = .019
	var glint := StandardMaterial3D.new()
	glint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glint.albedo_color = Color("dcc591")
	dust.material_override = glint
	add_child(dust)
	# A broad key on the hero layer keeps the silhouette legible in deep shade.
	var key := DirectionalLight3D.new()
	key.light_cull_mask = 2
	key.rotation_degrees = Vector3(-48,24,0)
	key.light_color = Color("ffe6be")
	key.light_energy = 1.18
	key.light_volumetric_fog_energy = 0
	add_child(key)
