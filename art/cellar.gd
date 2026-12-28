extends Node3D

const S = preload("shapes.gd")
const SLATE = ["434857","525562","565968","494e5b"]
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 17
	S.solid(self, Vector3(0,-0.2,0), Vector3(16,0.4,16))
	for x in range(-8,8):
		for z in range(-8,8):
			S.part(self, Vector3(x+0.5,-0.1,z+0.5), Vector3(.982,.2,.982), stone())
	for i in 4:
		wall(i)
	# Inlaid rings around the old drain.
	var height := 0.0
	for d in [4.6,4.42,3.98,3.9]:
		height += .007
		S.part(self, Vector3(0,height,0), Vector3(d,.006,d), "a28250" if d == 4.6 or d == 3.98 else "313442",32)
	for i in 8:
		var angle := i*PI/4
		S.part(self,Vector3(sin(angle),.034,cos(angle))*Vector3(2.1,1,2.1), Vector3(.16,.01,.16),"d2ac61").rotation.y = angle+PI/4
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55,-35,0)
	sun.light_color = Color("cedeff")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("99aed9")
	env.environment.ambient_light_energy = .46
	add_child(env)

func stone() -> String:
	return SLATE[rng.randi_range(0,3)]

func wall(index: int) -> void:
	var side := Node3D.new()
	side.rotation.y = index*PI/2
	add_child(side)
	S.solid(side,Vector3(0,1,-8.25),Vector3(16.5,3,.5))
	# Cut down the camera-facing walls without removing their collision.
	for row in (7 if index < 2 else 1):
		for i in 12:
			S.part(side,Vector3((i-5.5)*1.4+(row%2)*.5,row*.5+.22,-8.25),Vector3(1.38,.48,.5),stone())
	if index >= 2:
		return
	for x in [-7,-3,3,7]:
		S.part(side,Vector3(x,1.7,-8),Vector3(.66,3.4,.65),"373949")
		for y in [.22,3.22]:
			S.part(side,Vector3(x,y,-8),Vector3(.91,.42,.9),stone())
		S.part(side,Vector3(x,1.65,-7.55),Vector3(.16,.7,.18),"422b24")
		S.part(side,Vector3(x,2,-7.55),Vector3(.27,.46,.27),"ffba41",5,true)
		var fire := OmniLight3D.new()
		fire.position = Vector3(x,2.1,-7)
		fire.light_color = Color("ff8935")
		fire.light_energy = 5
		fire.omni_range = 6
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
