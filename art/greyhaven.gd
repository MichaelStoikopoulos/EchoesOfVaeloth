extends Node3D

const S = preload("shapes.gd")
const D = preload("../game/dungeon.gd")
const GOLD := "bd8c46"
const IRON := "333946"
var detailed := true
var rotors: Array[Node3D] = []

func build(route: D) -> void:
	rotors.clear()
	for item in get_children():
		item.queue_free()
	match route.room:
		D.Room.CELLAR:
			shrine(D.NORTH + Vector3.FORWARD*.65)
		D.Room.SLUICE:
			S.solid(self,Vector3(0,1,0),Vector3(1.95,2,.48))
			if detailed:
				var sluice := preload("sluice.gd").new()
				add_child(sluice)
				sluice.build(route)
				return
			for x in [-4.5,4.5]:
				channel(x,route.step)
			wheel(Vector3(0,1.08,0),1.0,route.crank)
			for i in 3:
				var pos: Vector3 = D.PLATES[i]
				var tint := "68f4df" if i < route.step else GOLD
				S.part(self,pos+Vector3.UP*.052,Vector3(1.34,.06,1.34),tint,12,i < route.step)
				S.part(self,pos+Vector3.UP*.09,Vector3(1.14,.02,1.14),IRON,12)
				for j in i+1:
					S.part(self,pos+Vector3((j-.5*i)*.19,.115,0),Vector3(.09,.025,.5),tint,0,true)
			if route.solved():
				for i in 6:
					S.part(self,D.EAST+Vector3(i*.25,.06,0),Vector3(.22,.1,2), "634130")
		D.Room.GALLERY:
			for x in [-5.0,5.0]:
				channel(x,1)
				S.solid(self,Vector3(x,1.5,-7.72),Vector3(3.1,3,.56))
				wheel(Vector3(x,1.53,-7.55),1.46,true)
				for offset in [-1,1]:
					S.part(self,Vector3(x+offset,1.75,-7.64),Vector3(.35,3.5,.35),GOLD,12)
			S.part(self,Vector3(0,1.5,-7.6),Vector3(1.85,2.9,.18),"174052")
			for i in 3:
				var glyph := Label3D.new()
				add_child(glyph)
				glyph.text = D.ORDER[i].to_upper()
				glyph.position = Vector3(0,.72+i*.76,-7.47)
				glyph.font_size = 64
				glyph.pixel_size = .005
				glyph.modulate = Color("ffe6a1")
		D.Room.STORE:
			S.solid(self,Vector3(-7.31,1,4),Vector3(1,2,5))
			S.solid(self,Vector3(4,1,-7.31),Vector3(5,2,1))
			for i in 4:
				crate(Vector3(-7.31,.53,-6+i))
				crate(Vector3(-6+i,.53,-7.31))
			S.solid(self,Vector3(-7.31,.5,-4.5),Vector3(1,1,4))
			S.solid(self,Vector3(-4.5,.5,-7.31),Vector3(4,1,1))
			for i in [2,3,4,5,6]:
				for y in 1+i%2:
					crate(Vector3(-7.31,.53+y*1.07,i))
					crate(Vector3(i,.53+y*1.07,-7.31))
			wheel(Vector3(-7.48,1.25,0),.78,true).rotation.y = PI/2
		D.Room.AQUEDUCT:
			for x in [-5,5]:
				channel(x,3)
			for side in [-1,1]:
				for i in 5:
					var shard := S.part(self,Vector3(side*(2+i*.33),.7,-7.36),
						Vector3(.35,1.7+sin(i),.38),"453078",5)
					shard.rotation.z = side*(i-2)*.24
			glow(Vector3(0,1.7,-6.8),"a487ff")
	for pos in route.actions().values():
		S.part(self,pos+Vector3.UP*.13,Vector3(.72,.018,.72),"ffcd72",8,true)
		S.part(self,pos+Vector3.UP*.145,Vector3(.62,.018,.62),IRON,8)

func _process(dt: float) -> void:
	for rotor in rotors:
		rotor.rotate_object_local(Vector3.BACK,dt*.35)

func glow(pos: Vector3, tint: String) -> void:
	var light := OmniLight3D.new()
	add_child(light)
	light.position = pos
	light.light_color = Color(tint)
	light.omni_range = 5
	light.light_energy = 4

func shrine(pos: Vector3) -> void:
	S.solid(self,pos+Vector3.UP*.5,Vector3(1.2,1,1.2))
	for i in 4:
		var width := 1.24-i*.2
		S.part(self,pos+Vector3.UP*(.12+i*.22),Vector3(width,.22,width),IRON if i%2 == 0 else GOLD,8)
	var gem := S.part(self,pos+Vector3.UP*1.51,Vector3(.47,.47,.47),"64fdea",0,true)
	gem.rotation = Vector3(.78,0,.78)
	glow(pos+Vector3.UP*1.65,"54ffd6")

func wheel(pos: Vector3, radius: float, spinning: bool) -> Node3D:
	var pivot := Node3D.new()
	add_child(pivot)
	pivot.position = pos
	pivot.scale = Vector3.ONE*radius
	for i in 16:
		var angle := TAU*i/16
		var point := Vector3(cos(angle),sin(angle),0)
		S.part(pivot,point,Vector3(.14,.41,.19),GOLD).rotation.z = angle
		if i%2 == 0:
			S.part(pivot,point*.54,Vector3(.94,.12,.12),IRON).rotation.z = angle
	S.part(pivot,Vector3.ZERO,Vector3(.5,.4,.5),GOLD,12).rotation.x = PI/2
	if spinning:
		rotors.append(pivot)
		S.part(pivot,Vector3(.73,0,.2),Vector3(.1,.1,.4),GOLD)
	return pivot

func channel(x: float, level: int) -> void:
	S.part(self,Vector3(x,.01,0),Vector3(1.5,.02,16),"111c29")
	if level < 3:
		var water := S.part(self,Vector3(x,.026,0),Vector3(1.36-level*.38,.01,16),"187485")
		var material := ShaderMaterial.new()
		material.shader = preload("current.gdshader")
		water.material_override = material
	for edge in [-.76,.76]:
		S.part(self,Vector3(x+edge,.04,0),Vector3(.1,.08,16),GOLD)
	for i in range(-16,16):
		S.part(self,Vector3(x,.05,i*.5),Vector3(1.5,.06,.12),IRON)

func crate(pos: Vector3) -> void:
	S.part(self,pos,Vector3(.96,1,.96),"653f29")
	for y in [-.41,.41]:
		S.part(self,pos+Vector3.UP*y,Vector3(1.01,.14,1.01),"ab7547")
	S.part(self,pos,Vector3(.13,1.16,1.02),"ad8351").rotation.z = .65
