extends Node3D

const Layout = preload("../game/sewer_layout.gd")
const Shapes = preload("shapes.gd")
const WIDTH := 1.65 # Half width of the passage and the arch in metres.
var stone: StandardMaterial3D
var meshes := {}
class Wall:
	var panel: MeshInstance3D
	var bounds: AABB
	var full: Mesh
	var low: Mesh

var walls: Array[Wall] = []

func _ready() -> void:
	var source := preload("preview/environment/sewers/Sewer_Room_01.glb").instantiate()
	var original := source.find_children("*","MeshInstance3D",true,false)[0] as MeshInstance3D
	stone = original.get_active_material(0).duplicate()
	stone.roughness = .92
	stone.albedo_color = Color("c2c6c5")
	source.free()
	var kit := preload("sewer/Greyhaven.glb").instantiate()
	for piece in kit.get_children():
		meshes[piece.name] = piece.mesh
	kit.free()
	lighting()
	var exits := {}
	for id in Layout.ROOMS:
		exits[id] = []
	for edge in Layout.LINKS:
		var a := Layout.center(edge[0])
		var b := Layout.center(edge[1])
		var dir := a.direction_to(b)
		exits[edge[0]].append(dir)
		exits[edge[1]].append(-dir)
		passage(a+dir*Layout.radius(edge[0]), b-dir*Layout.radius(edge[1]))
	for id in Layout.ROOMS:
		chamber(Layout.center(id),Layout.radius(id),exits[id])

func place(piece: String, point: Vector3, axes: Basis, wall := false) -> void:
	var panel := MeshInstance3D.new()
	panel.mesh = meshes[piece]
	panel.material_override = stone
	panel.transform = Transform3D(axes,point)
	add_child(panel)
	if wall:
		var section := Wall.new()
		section.panel = panel
		section.full = panel.mesh
		section.low = meshes[piece+"Base"]
		section.bounds = (panel.transform * panel.get_aabb()).grow(.65)
		walls.append(section)

func chamber(center: Vector3, radius: float, exits: Array) -> void:
	Shapes.solid(self,center-Vector3.UP*.2,Vector3(radius*2,.4,radius*2))
	var scale_factor := radius/8
	var scale_xz := Vector3(scale_factor,1,scale_factor)
	place("Floor",center,Basis.IDENTITY.scaled(scale_xz))
	for i in 4:
		var dir: Vector3 = [Vector3.FORWARD,Vector3.LEFT,Vector3.BACK,Vector3.RIGHT][i]
		var tangent := dir.cross(Vector3.UP)
		var open := dir in exits
		var panel: String = "North" if open else ["South","West","South","East"][i]
		var turns := i if open else (2 if i == 0 else 0)
		var axes := Basis(Vector3.UP,turns*PI/2).scaled(scale_xz)
		place(panel,center,axes,true)
		var gap := WIDTH * scale_factor if open else 0.0
		var middle := center + dir*(radius+.5)
		for side in [-1,1]:
			var pos: Vector3 = middle + tangent*side*(radius+gap)/2
			Shapes.solid(self,pos,tangent.abs()*(radius-gap)+dir.abs()+Vector3.UP*8)
		if open:
			glow(center+dir*(radius-1.6)+Vector3.UP*2.7,Color("ffb871"),5.8,2.4)
	glow(center+Vector3.UP*4,Color("afd9ff"),radius+2,2.3)

func passage(start: Vector3, end: Vector3) -> void:
	var dir := start.direction_to(end)
	var tangent := dir.cross(Vector3.UP)
	var axes := Basis(Vector3.UP,Vector3.FORWARD.signed_angle_to(dir,Vector3.UP))
	var length := start.distance_to(end)
	var center := (start+end)/2
	Shapes.solid(self,center-Vector3.UP*.2,dir.abs()*length+tangent.abs()*WIDTH*2+Vector3.UP*.4)
	for side in [-1,1]:
		Shapes.solid(self,center+tangent*side*(WIDTH+.5),dir.abs()*length+tangent.abs()+Vector3.UP*8)
	var count := maxi(1,roundi(length/6))
	var step := length/count
	for i in count:
		var pos := start + dir*step*(i+.5)
		place("Paving",pos-Vector3.UP*.02,axes.scaled_local(Vector3(1.48,1,(step+.08)/6)))
		for side in [-1,1]:
			var wall_axes := axes*Basis(Vector3.UP,side*PI/2)
			place("Passage",pos+tangent*side*1.94,wall_axes.scaled_local(Vector3((step+.05)/5.7,1,1)),true)
	glow(center+Vector3.UP*2.8,Color("87c2d4"),7,3.2)

func cutaway(point: Vector3, view: Vector3) -> void:
	# Hide only panels between the party and the camera, including both
	# sides of a threshold while walking directly under its arch.
	var eye := point+Vector3.UP*.6
	var end := eye+view*10
	for wall in walls:
		var mesh := wall.low if wall.bounds.intersects_segment(eye,end) else wall.full
		if wall.panel.mesh != mesh:
			wall.panel.mesh = mesh

func glow(pos: Vector3, color: Color, distance: float, energy: float) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.omni_range = distance
	light.light_energy = energy
	light.omni_attenuation = .65
	add_child(light)

func lighting() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("080b0f")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("aabfd4")
	env.ambient_light_energy = .42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58,-36,0)
	sun.light_energy = .48
	sun.light_color = Color("ebf6ff")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42
	add_child(sun)
