extends "dungeon_kit.gd"

const TIMBER := "613c29"
const BAND := "987043"
const PARCHMENT := "e2c38d"
const MORTAR := "434442"
var rng := RandomNumberGenerator.new()
var lamps: Array[OmniLight3D] = []
var time := 0.0

func build(route: D) -> void:
	rng.seed = 919 + route.room
	add_to_group("vaults")
	var pavement := MeshInstance3D.new()
	pavement.mesh = PlaneMesh.new()
	pavement.mesh.size = Vector2(16,16)
	var mat := ShaderMaterial.new()
	mat.shader = preload("flagstone.gdshader")
	mat.set_shader_parameter("flags",preload("flags.png"))
	mat.set_shader_parameter("grain",MINERAL)
	mat.set_shader_parameter("layers",preload("masonry/rock_albedo.jpg"))
	mat.set_shader_parameter("detail",preload("masonry/texture_bricks_normal.jpg"))
	mat.set_shader_parameter("seal_radius",3.15 if route.room == D.Room.CELLAR else 4.12)
	pavement.material_override = mat
	add_child(pavement)
	perimeter()
	character_light()
	finish()
	for rotation_index in 4:
		var wall := Node3D.new()
		add_child(wall)
		wall.rotation.y = rotation_index*PI/2
		arcade(wall,route.room)
		finish_wall(wall)
	# Cool ceiling light opposed by amber fire in the lower recesses.
	var shaft := SpotLight3D.new()
	shaft.position = Vector3(3.2,8.5,-4)
	shaft.look_at_from_position(shaft.position,Vector3(-1,0,1))
	shaft.light_color = Color("99cff8") if route.room != D.Room.AQUEDUCT else Color("b295ff")
	shaft.light_energy = 8.2
	shaft.spot_range = 15
	shaft.spot_angle = 20
	shaft.spot_angle_attenuation = 1.65
	shaft.light_volumetric_fog_energy = 4
	shaft.shadow_enabled = true
	add_child(shaft)
	for i in 145:
		var p := Vector3(rng.randf_range(-7.75,7.75),.021,-7.7+pow(rng.randf(),3)*2.6)
		if i%2:
			p = Vector3(p.z,p.y,p.x)
		var r := rng.randf_range(.025,.16)
		part(p,Vector3(r*1.8,r*.83,r),STONE if i%3 else MORTAR,5,Vector3(.32,i,.21))
	if route.room == D.Room.CELLAR:
		for p in [Vector3(-6.96,0,4.7),Vector3(-7.16,0,5.63),Vector3(3.6,0,-7.42),Vector3(4.53,0,-7.38)]:
			cask(p)
	if route.room == D.Room.STORE:
		for x in [-5.0,-3.96,3.8,5.1]:
			cask(Vector3(x,0,-6.09))
	if route.room == D.Room.AQUEDUCT:
		for i in 15:
			var a := i*TAU/15
			candles(Vector3(cos(a)*4.48,0,sin(a)*4.48),4)
	finish()

func arcade(wall: Node3D, room: int) -> void:
	var basis_y := wall.rotation.y
	var panel := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = Vector3(16.6,7,.6)
	panel.mesh = shape
	panel.position = Vector3(0,3.5,-8.34)
	panel.material_override = Bulkhead.masonry(true)
	wall.add_child(panel)
	for x in [-5.4,0,5.4]:
		var radius := 1.77 if x == 0 else 1.55
		var h := 2.5
		var center := Vector3(x,h,-7.987)
		var axis := Vector3(0,basis_y,0)
		var dark := "111313"
		part(wall.transform*Vector3(x,h*.5,-7.99),Vector3(radius*2,h,.086),dark,0,axis)
		part(wall.transform*center,Vector3(radius*2,.09,radius*2),dark,48,Vector3(PI/2,basis_y,0))
		for i in range(-6,7):
			var dx := i*radius/6.4
			var height := h+sqrt(radius*radius-dx*dx)
			part(wall.transform*Vector3(x+dx,height*.5,-7.88),Vector3(.065,height,.086),IRON,0,axis)
		for y in [.34,1.93,2.6]:
			part(wall.transform*Vector3(x,y,-7.82),Vector3(radius*2,.11,.08),IRON,0,axis)
		for i in 21:
			var a := (i+.5)*PI/21
			var ray := Vector3(cos(a),sin(a),0)
			var pos := center+ray*(radius+.25)+Vector3.BACK*.14
			var rot := Vector3(0,basis_y,a)
			part(wall.transform*pos,Vector3(.56 if i!=10 else .78,(radius+.25)*.151,.52),
				STONE if i%4 else MORTAR,0,rot)
			part(wall.transform*(pos+ray*.345),Vector3(.134,(radius+.6)*.15,.66),MORTAR,0,rot)
		for s in [-1,1]:
			for i in 6:
				var pos := Vector3(x+s*(radius+.25),h*(i+.5)/6,-7.86)
				part(wall.transform*pos,Vector3(.52,h/6-.016,.5),STONE,0,axis)
			var base := wall.transform*Vector3(x+s*(radius+.18),0,-7.38)
			if room != D.Room.STORE:
				candles(base,7)
		if x != 0 and room != D.Room.GALLERY:
			banner(wall,x, "662530" if room == D.Room.CELLAR else "214344")
	for x in [-7.82,-2.68,2.68,7.82]:
		for i in 12:
			var width := .93 if i in [0,1,6,9,10] else .71
			var pos := wall.transform*Vector3(x,.26+i*.53,-7.81)
			part(pos,Vector3(width,.51,width),MORTAR,8)
			if i in [1,6,10]:
				part(pos+Vector3.UP*.23,Vector3(width+.075,.084,width+.075),BAND,8)
		if absf(x)<4:
			var foot := wall.transform*Vector3(x,1.06,-7.16)
			lamps.append(lantern(foot))
			var brace := Vector3(0,basis_y,0)
			part(foot+wall.basis.z*-.28,Vector3(.12,.13,.67),IRON,0,brace)
	for y in [4.94,5.24,5.48]:
		part(wall.transform*Vector3(0,y,-7.93),Vector3(16.3,.22,.59),STONE,0,Vector3(0,basis_y,0))
	for i in 78:
		var x := i*.2-7.7
		var y := 4.7-.64*absf(sin(x*.59))
		part(wall.transform*Vector3(x,y,-7.38),Vector3(.23,.059,.059),IRON,0,Vector3(0,basis_y,-.33*sin(x*1.18)))

func banner(wall: Node3D, x: float, color: String) -> void:
	var yaw := wall.rotation.y
	for i in 26:
		var u := (i-12.5)/13
		var bottom := .78+.48*absf(u)+rng.randf_range(0,.13)
		var p := Vector3(x+u*.88,(bottom+4.86)/2,-7.54+.062*sin(u*13))
		part(wall.transform*p,Vector3(.074,4.86-bottom,.084),BAND if i in [1,24] else color,0,Vector3(0,yaw,0))
	for i in 24:
		if i%8 == 0:
			continue
		var a := TAU*i/24
		var p := Vector3(x+.49*cos(a),2.71+.49*sin(a),-7.412)
		part(wall.transform*p,Vector3(.076,.137,.03),BAND,0,Vector3(0,yaw,a))
	part(wall.transform*Vector3(x,2.71,-7.41),Vector3(.22,.22,.03),BAND,0,Vector3(0,yaw,PI/4))

func cask(p: Vector3) -> void:
	preload("shapes.gd").solid(self,p+Vector3.UP*.56,Vector3(.88,1.12,.88))
	for i in 16:
		var a := i*TAU/16
		var ray := Vector3(sin(a),0,cos(a))
		part(p+ray*.42+Vector3.UP*.57,Vector3(.165,1.13,.073),TIMBER if i%3 else "704a34",0,Vector3(0,a,0))
	for y in [.12,.32,.88,1.06]:
		part(p+Vector3.UP*y,Vector3(.95,.071,.95),IRON,16)
	part(p+Vector3.UP*1.09,Vector3(.83,.065,.83),TIMBER,16)

func candles(center: Vector3,count: int) -> void:
	for i in count:
		var h := rng.randf_range(.095,.45)
		var p := center + Vector3(rng.randf_range(-.29,.29),0,rng.randf_range(-.21,.21))
		part(p+Vector3.UP*h*.5,Vector3(.072,h,.072),PARCHMENT,8)
		part(p+Vector3.UP*(h+.042),Vector3(.032,.074,.032),FIRE,6)

func _process(dt: float) -> void:
	time += dt
	for i in lamps.size():
		lamps[i].light_energy = 6.1+.44*sin(9*time+3*i)+.28*sin(16*time+i)
