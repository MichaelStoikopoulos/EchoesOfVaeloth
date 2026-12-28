extends Node3D

const S = preload("shapes.gd")
const SLATE = ["41494c","424849","454d51","464d50"]
var sides: Array[Node3D] = []
var paving := Node3D.new()
var sun := DirectionalLight3D.new()
var rim := DirectionalLight3D.new()
var env := WorldEnvironment.new()
var grain: ImageTexture
var stones := {}
var fires: Array[OmniLight3D] = []
var elapsed := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 17
	var noise := FastNoiseLite.new()
	noise.frequency = .06
	noise.fractal_octaves = 5
	var surface := noise.get_seamless_image(256, 256)
	surface.generate_mipmaps()
	grain = ImageTexture.create_from_image(surface)
	S.solid(self, Vector3(0,-0.2,0), Vector3(16,0.4,16))
	add_child(paving)
	for z in range(-8, 8):
		var x := -8.0
		while x < 8:
			var width := rng.randf_range(.96, 1.75)
			if 8 - x - width < .67:
				width = 8 - x
			masonry(paving, Vector3(x + width/2, -.1, z+.5), Vector3(width-.014, .2, .986))
			x += width
	for i in 4:
		wall(i)
	# Inlaid rings around the old drain.
	var height := 0.0
	for d in [4.6,4.42,3.98,3.9]:
		height += .007
		if d == 4.6 or d == 3.98:
			S.part(paving, Vector3(0,height,0), Vector3(d,.006,d), "94683c",48)
		else:
			masonry(paving, Vector3(0,height,0), Vector3(d,.006,d), 48, "323f44")
	for i in 8:
		var angle := i*PI/4
		S.part(paving,Vector3(sin(angle),.034,cos(angle))*Vector3(2.1,1,2.1), Vector3(.16,.01,.16),"d2ac61").rotation.y = angle+PI/4
	sun.rotation_degrees = Vector3(-55,-35,0)
	sun.light_color = Color("ddf2ff")
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	add_child(sun)
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("bacde0")
	env.environment.ambient_light_energy = .43
	add_child(env)
	rim.rotation_degrees = Vector3(-32, 145, 0)
	rim.light_color = Color("ffdeb8")
	rim.light_energy = .31
	add_child(rim)

func _process(dt: float) -> void:
	elapsed += dt
	for i in fires.size():
		var t := elapsed * 8 + i * 2.61
		fires[i].light_energy = 3.0 + .23 * sin(t) + .17 * sin(t * 2.43)

func masonry(parent: Node3D, pos: Vector3, size: Vector3, sides := 0, tint := "") -> void:
	var piece := S.part(parent, pos, size, "ffffff", sides)
	if tint.is_empty():
		tint = stone()
	var key := tint + str(sides)
	if stones.has(key):
		piece.material_override = stones[key]
		return
	var mat := ShaderMaterial.new()
	stones[key] = mat
	mat.shader = preload("stone.gdshader")
	mat.set_shader_parameter("grain", grain)
	mat.set_shader_parameter("slate", Color(tint))
	mat.set_shader_parameter("block", sides == 0)
	piece.material_override = mat

func stone() -> String:
	return SLATE[rng.randi_range(0,3)]

func wall(index: int) -> void:
	var side := Node3D.new()
	side.rotation.y = index*PI/2
	add_child(side)
	sides.append(side)
	S.solid(side,Vector3(0,1,-8.25),Vector3(16.5,3,.5))
	# Cut down the camera-facing walls without removing their collision.
	for row in (7 if index < 2 else 1):
		for i in 12:
			masonry(side, Vector3((i-5.5)*1.4+(row%2)*.5,row*.5+.22,-8.25),Vector3(1.38,.48,.5))
	if index >= 2:
		return
	for x in [-7,-3,3,7]:
		S.part(side,Vector3(x,1.7,-8),Vector3(.66,3.4,.65),"373949")
		for y in [.22,3.22]:
			S.part(side,Vector3(x,y,-8),Vector3(.91,.42,.9),stone())
		S.part(side,Vector3(x,1.65,-7.55),Vector3(.16,.7,.18),"422b24")
		S.part(side,Vector3(x,1.81,-7.55),Vector3(.4,.19,.4),"87603c",8)
		for j in 3:
			var flame := S.part(side,Vector3(x+.06*(j-1),2.02,-7.55),
				Vector3(.13,.5-.13*abs(j-1),.18),"ffdb70" if j==1 else "ff9427",5,true)
			flame.rotation.z = (1-j)*.37
		var fire := OmniLight3D.new()
		fire.position = Vector3(x,2.1,-7)
		fire.light_color = Color("ff8935")
		fires.append(fire)
		fire.omni_range = 5.2
		side.add_child(fire)
	S.part(side,Vector3(0,1,-7.97),Vector3(2,2,.1),"080a11")
	S.part(side,Vector3(0,1.65,-7.96),Vector3(2,.1,2),"080a11",24).rotation.x = PI/2
	for i in range(-4,5):
		S.part(side,Vector3(i*.22,1,-7.83),Vector3(.08,2,.09),"302a2a")
	for i in 13:
		var a := PI*i/12
		S.part(side,Vector3(1.2*cos(a),1.65+1.2*sin(a),-7.8),Vector3(.46,.3,.5),stone()).rotation.z = a
	for x in [-1.2,1.2]:
		S.part(side,Vector3(x,.8,-7.8),Vector3(.46,1.6,.5),stone())

func dungeon_lighting(enabled: bool) -> void:
	paving.visible = not enabled
	for side in sides:
		side.visible = not enabled
	var scene := env.environment
	scene.background_mode = Environment.BG_COLOR if enabled else Environment.BG_CLEAR_COLOR
	scene.background_color = Color("10191d")
	scene.tonemap_mode = Environment.TONE_MAPPER_FILMIC if enabled else Environment.TONE_MAPPER_LINEAR
	scene.tonemap_exposure = 1.13 if enabled else 1.0
	scene.glow_enabled = enabled
	scene.glow_intensity = .65
	scene.fog_enabled = enabled
	scene.fog_density = .006
	scene.fog_sky_affect = .18
	scene.fog_light_color = Color("55747c")
	scene.fog_light_energy = .25
	if RenderingServer.get_current_rendering_method() == "forward_plus":
		scene.ssao_enabled = enabled
		scene.ssao_radius = .55
		scene.ssao_intensity = 2.2
		scene.volumetric_fog_enabled = enabled
		scene.volumetric_fog_density = .004
		scene.volumetric_fog_length = 36
		scene.volumetric_fog_albedo = Color("8ba3ab")
	sun.light_energy = .37 if enabled else 1.0
	sun.light_color = Color("a3d8ed") if enabled else Color("ddf2ff")
	rim.light_energy = .18 if enabled else .31
	env.environment.ambient_light_energy = .31 if enabled else .43
