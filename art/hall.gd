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
	# One UV-mapped shell, four layouts. Reuse the embedded stone maps
	# without carrying a second texture atlas in the Blender export.
	var source := preload("preview/environment/sewers/Sewer_Room_01.glb").instantiate()
	var stone := (source.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D).get_active_material(0).duplicate() as StandardMaterial3D
	stone.albedo_color = Color("c2c6c5")
	stone.roughness = .92
	source.free()
	var kit := preload("sewer/Greyhaven.glb").instantiate()
	for piece in kit.get_children():
		piece.owner = null
	var layout: String = {D.Room.CELLAR:"Cellar", D.Room.GALLERY:"Gallery",
		D.Room.STORE:"Store", D.Room.AQUEDUCT:"Aqueduct"}[route.room]
	var turns := 1 if route.room == D.Room.STORE else (2 if route.room == D.Room.GALLERY else 0)
	var floor_mesh := kit.get_node("Floor") as MeshInstance3D
	kit.remove_child(floor_mesh)
	floor_mesh.material_override = stone
	floor_mesh.rotation.y = turns*PI/2
	add_child(floor_mesh)
	var detail := kit.get_node(layout)
	kit.remove_child(detail)
	add_child(detail)
	# Keep the cut edges low and solid when the near walls are hidden.
	surface(Vector3(0,-1.34,0),58,58,true)
	part(Vector3(0,-.8,0),Vector3(17.65,1.22,17.65),DARK)
	for side in 4:
		var angle := side*PI/2
		for i in 16:
			var curb := Vector3(i-7.5,-.05,-8.32).rotated(Vector3.UP,angle)
			part(curb,Vector3(.986,.43,.84),MORTAR,0,Vector3(0,angle,0))
	character_light()
	finish()
	for i in 4:
		var wall := Node3D.new()
		wall.rotation.y = (i+turns)*PI/2
		add_child(wall)
		var panel := kit.get_node(["North","West","South","East"][i]) as MeshInstance3D
		kit.remove_child(panel)
		panel.material_override = stone
		panel.rotation.y = -i*PI/2
		wall.add_child(panel)
		dress_wall(wall,route.room,i==0)
		finish_wall(wall)
	kit.free()
	# Cool ceiling light opposed by amber fire in the lower recesses.
	var shaft := SpotLight3D.new()
	shaft.position = Vector3(3.2,8.5,-4)
	shaft.look_at_from_position(shaft.position,Vector3(-1,0,1))
	shaft.light_color = Color("99cff8") if route.room != D.Room.AQUEDUCT else Color("b295ff")
	shaft.light_energy = 6.1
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

func dress_wall(wall: Node3D, room: int, portal: bool) -> void:
	var yaw := Vector3(0,wall.rotation.y,0)
	if portal:
		# Recess the bars behind the existing arch. Collision stays at the
		# threshold while the route handles travel at the interaction marker.
		part(wall.transform*Vector3(0,2.4,-9.41),Vector3(3.8,5,.12),"101619",0,yaw)
		for j in range(-5,6):
			part(wall.transform*Vector3(j*.28,2.3,-8.85),Vector3(.06,4.6,.08),IRON,0,yaw)
		for h in [.48,2.42,3.54]:
			part(wall.transform*Vector3(0,h,-8.85),Vector3(3.16,.11,.09),BRASS,0,yaw)
	for sign_x in [-1,1]:
		# Close the diagonal seam where only one of two walls is visible.
		var cap := wall.transform*Vector3(sign_x*8.33,2.52,-8.37)
		part(cap,Vector3(.93,5.04,.93),MORTAR,0,yaw)
		for height in [-2.27,-1.95,1.88,2.29]:
			part(cap+Vector3.UP*height,Vector3(1.02,.16,1.02),STONE,0,yaw)
		var foot := wall.transform*Vector3(sign_x*2.52,1.04,-7.46)
		lamps.append(lantern(foot))
		part(foot+Vector3(0,.1,0)-wall.basis.z*.27,Vector3(.17,.17,.76),IRON,0,yaw)
		if room == D.Room.CELLAR or room == D.Room.AQUEDUCT:
			banner(wall,sign_x*5.24,"662530" if room == D.Room.CELLAR else "214344")
			candles(wall.transform*Vector3(sign_x*3.22,0,-7.23),6)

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
