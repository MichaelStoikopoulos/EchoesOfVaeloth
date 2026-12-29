extends "dungeon_kit.gd"

func build(route: D) -> void:
	surface(Vector3.ZERO,16,16)
	perimeter()
	finish()
	for west in [false,true]:
		var wall := Bulkhead.new()
		add_child(wall)
		wall.build(self,west,route.step)
		finish_wall(wall)
	character_light()
	spinning = route.crank
	rotor = Node3D.new()
	add_child(rotor)
	rotor.position = Vector3(0,1.21,0)
	rotor.rotation.y = .81
	capstan()
	for side in [-1,1]:
		race(side*4.67,route.step)
		lantern(Vector3(side*3.04,0,-side*3.74))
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
	var rng := RandomNumberGenerator.new()
	rng.seed = 572 if x < 0 else 614
	part(Vector3(x,.01,0),Vector3(2.68,.012,16),"13191e")
	if step < 3:
		surface(Vector3(x,.024,0),2.65-step*.61,16,true)
		var bounce := OmniLight3D.new()
		bounce.position = Vector3(x,.8,-6.8)
		bounce.light_color = Color("57c3c0")
		bounce.light_energy = 2.4
		bounce.omni_range = 4
		add_child(bounce)
	for side in [-1,1]:
		for i in 21:
			var point := Vector3(x+side*1.36,.05,i*.76-7.6)
			part(point,Vector3(.32,.13,.741),STONE if i%3 else DARK)
			for j in 4:
				var pos := point+Vector3(-side*.147,.021,rng.randf_range(-.37,.37))
				part(pos,Vector3(.16,.104,.18),"434635" if j%2 else IRON,6,Vector3(.29,i+j,.13))
		# Low bronze mooring posts at the ends of the three crossings.
		for z in [-5.,0.,5.]:
			for d in [-.94,.94]:
				var foot := Vector3(x+side*1.37,0,z+d)
				part(foot+Vector3.UP*.28,Vector3(.15,.55,.15),DARK,10)
				for y in [.16,.46,.54]:
					part(foot+Vector3.UP*y,Vector3(.181,.044,.181),BRASS,10)
		for z in [-2.5,2.5]:
			for i in 20:
				var t := i/19.0
				var point := Vector3(x+side*1.37,.45-.68*t*(1.-t),z+3.12*(t-.5))
				part(point,Vector3(.045,.044,.18),IRON,0,Vector3(.22-.44*t,0,0))
	# Recessed crossbars keep the shallow channels traversable.
	for i in 16:
		part(Vector3(x,.036,i-7.5),Vector3(2.65,.025,.048),DARK)
	for z in [-5.0,0.0,5.0]:
		for i in 11:
			part(Vector3(x,.073,z+(i-5)*.156),Vector3(2.86,.079,.146),"664b34" if i%3 else "533923")
		for side in [-1,1]:
			part(Vector3(x+side*1.1,.116,z),Vector3(.083,.022,1.71),IRON)
			for j in range(-2,3):
				part(Vector3(x+side*1.1,.13,z+j*.31),Vector3(.043,.023,.043),BRASS,6)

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
