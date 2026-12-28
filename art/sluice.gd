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
var materials := {}
var batches := {}
var rotor := Node3D.new()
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

func build(route: D) -> void:
	surface(Vector3.ZERO,16,16)
	# Dark lower cistern beyond the cutaway walls.
	surface(Vector3(0,-1.34,0),58,58,true)
	for axis in [Vector3.RIGHT,Vector3.BACK]:
		for i in 16:
			var base: Vector3 = axis*7.84 + axis.rotated(Vector3.UP,PI/2)*(i-7.5)
			part(base-Vector3.UP*.8,Vector3(.96,1.63,.96),DARK)
			part(base+Vector3.UP*.04,Vector3(.98,.19,.98),STONE)
			if i%3 == 0:
				part(base+Vector3.UP*.28,Vector3(.24,.68,.24),IRON,10)
				part(base+Vector3.UP*.51,Vector3(.27,.07,.27),BRASS,10)
	for west in [false,true]:
		var wall := Bulkhead.new()
		add_child(wall)
		wall.build(self,west,route.step)
	# A broad key on the hero layer keeps the silhouette legible in deep shade.
	var key := DirectionalLight3D.new()
	key.light_cull_mask = 2
	key.rotation_degrees = Vector3(-48,24,0)
	key.light_color = Color("ffe6be")
	key.light_energy = 1.65
	key.light_volumetric_fog_energy = 0
	add_child(key)
	spinning = route.crank
	add_child(rotor)
	rotor.position = Vector3(0,1.21,0)
	rotor.rotation.y = .55
	capstan()
	for side in [-1,1]:
		race(side*4.5,route.step)
		lantern(Vector3(side*3.48,0,-side*3.6))
	for i in 3:
		plate(i,i < route.step)
	if route.solved():
		for i in 6:
			part(D.EAST+Vector3(i*.25,.06,0),Vector3(.22,.1,2),"634130")
	finish()

func _process(dt: float) -> void:
	if spinning:
		rotor.rotate_object_local(Vector3.BACK,dt*.24)

func capstan() -> void:
	for i in 48:
		var angle := TAU*i/48
		var axis := Vector3(sin(angle),0,cos(angle))
		var turn := Vector3(0,angle,0)
		part(axis*2.03+Vector3.UP*.016,Vector3(.26,.03,.35),IRON if i%2 else DARK,0,turn)
		for radius in [1.84,2.22]:
			part(axis*radius+Vector3.UP*.03,Vector3(.132*radius,.025,.048),BRASS,0,turn)
		if i%2 == 0:
			part(axis*2.03+Vector3.UP*.04,Vector3(.066,.03,.066),BRASS,8)
	for i in 5:
		var w := 1.65-i*.17
		part(Vector3.UP*(.05+.1*i),Vector3(w,.1,w),BRASS if i==1 else IRON,16)
	part(Vector3(-.2,.82,-.32),Vector3(.48,1.18,.48),DARK,8)
	for i in 32:
		var a := i*TAU/32
		var axis := Vector3(cos(a),sin(a),0)
		var rot := Vector3(0,0,a)
		part(axis*.98,Vector3(.12,.198,.16),BRASS,0,rot,true)
		part(axis*.86,Vector3(.085,.17,.12),IRON,0,rot,true)
		if i%4 == 0:
			part(axis*.58,Vector3(.79,.085,.12),BRASS,0,rot,true)
			part(axis*.94,Vector3(.21,.17,.21),DARK,0,rot,true)
			part(axis*.94+Vector3.BACK*.105,Vector3(.074,.05,.074),BRASS,8,Vector3(PI/2,0,0),true)
	for i in 4:
		var d := .54-i*.108
		part(Vector3.BACK*i*.066,Vector3(d,.11,d),BRASS if i%2 else DARK,12,Vector3(PI/2,0,0),true)
	if spinning:
		part(Vector3(.76,0,.24),Vector3(.09,.47,.09),BRASS,10,Vector3(PI/2,0,0),true)

func race(x: float, step: int) -> void:
	part(Vector3(x,.01,0),Vector3(1.84,.01,16),"13191e")
	if step < 3:
		surface(Vector3(x,.024,0),1.81-step*.46,16,true)
	for side in [-1,1]:
		for i in 16:
			var point := Vector3(x+side*.96,.05,i-7.5)
			part(point,Vector3(.23,.14,.98),STONE)
			part(point+Vector3.UP*.08,Vector3(.06,.027,.985),IRON)
		for i in 32:
			part(Vector3(x+side*.77,.09,i*.5-7.75),Vector3(.08,.065,.08),BRASS,8)
	for i in 32:
		part(Vector3(x,.06,i*.5-7.75),Vector3(1.84,.037,.036),DARK)
	for z in [-5.0,0.0,5.0]:
		for i in 7:
			part(Vector3(x,.078,z+(i-3)*.17),Vector3(2,.085,.14),IRON)
		for edge in [-.63,.63]:
			part(Vector3(x,.125,z+edge),Vector3(2,.025,.044),BRASS)

func lantern(base: Vector3) -> void:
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

func plate(i: int, active: bool) -> void:
	var p: Vector3 = D.PLATES[i]
	var tint := LIT if active else BRASS
	part(p+Vector3.UP*.032,Vector3(1.59,.07,1.59),DARK,32)
	part(p+Vector3.UP*.076,Vector3(1.43,.04,1.43),tint,32)
	part(p+Vector3.UP*.103,Vector3(1.32,.031,1.32),IRON,32)
	for j in 12:
		var a := TAU*j/12
		part(p+Vector3(.59*cos(a),.124,.59*sin(a)),Vector3(.043,.024,.043),tint,6)
	var glyph := Sprite3D.new()
	glyph.add_to_group("sluice_plates")
	glyph.texture = preload("sigils.svg")
	glyph.hframes = 3
	glyph.frame = i
	glyph.pixel_size = .0042
	glyph.position = p+Vector3.UP*.128
	glyph.rotation = Vector3(-PI/2,PI/4,0)
	glyph.modulate = Color(LIT if active else "f7c071")
	add_child(glyph)
