extends "props.gd"

const HeroPose = preload("hero_pose.gd")
const SETS := {
	"Durgan": ["Durgan_Hammer_1H","Durgan_BattleAxe_2H"],
	"Kael": ["Ranger_Longbow_Unstrung","Ranger_GreenGreatsword_2H"],
	"Elyndra": ["Mage_Staff","Mage_BlueLongsword_1H"],
	"Nyssara": ["Rogue_RedDagger","Rogue_RedShortsword"]
}
var hero: String
var second_blade: Node3D
var strings: Array[MeshInstance3D] = []
var arrow: MeshInstance3D
var crystal: MeshInstance3D
var marker: Node3D
var second_arc := MeshInstance3D.new()

func mount(asset: String, bone: String) -> Node3D:
	var scene: PackedScene = load("res://art/preview/weapons/"+asset+".glb")
	var item := scene.instantiate() as Node3D
	socket(bone).add_child(item)
	return item

func setup(skeleton: Skeleton3D) -> void:
	rig = skeleton
	var assets: Array = SETS[hero]
	hammer = mount(assets[0], "LeftHand" if hero == "Kael" else "RightHand")
	maul = mount(assets[1], "RightHand")
	marker = maul.find_child("OffHandGrip",true,false)
	match hero:
		"Durgan":
			shield = mount("Durgan_Shield","LeftForeArm")
		"Kael":
			for i in 2:
				strings.append(Shape.part(hammer,Vector3.ZERO,Vector3.ONE,"e9cf93",4))
			arrow = Shape.part(hammer,Vector3.ZERO,Vector3.ONE,"d7ad64",6)
		"Elyndra":
			crystal = MeshInstance3D.new()
			crystal.position = Vector3(0,.866,0)
			var gem := SphereMesh.new()
			gem.radial_segments = 8
			gem.rings = 3
			gem.height = 1
			var glow := StandardMaterial3D.new()
			glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			glow.albedo_color = Color("98eeff")
			gem.material = glow
			crystal.mesh = gem
			hammer.add_child(crystal)
		"Nyssara":
			shield = mount(assets[0],"LeftHand")
			second_blade = mount(assets[1],"LeftHand")
	hammer.add_child(arc)
	maul.add_child(sweep)
	rig.add_child(second_arc)
	var builder := preload("../figure.gd").new()
	var reach := .32 if hero=="Nyssara" else .42
	var length: float = {"Durgan":.93,"Kael":1.14,"Nyssara":.59,"Elyndra":.86}[hero]
	builder.arc(arc,reach*.74,reach,0,.92,Color("ffcd68be"))
	builder.arc(sweep,length*.81,length,0,.81,Color("ffce9399"))
	builder.arc(second_arc,.26,.33,0,.92,Color("ff997baa"))
	builder.trail.free()
	builder.free()

func attach(item: Node3D, axes: Basis, grip: Vector3) -> void:
	var socket_node := item.get_parent() as BoneAttachment3D
	var bone := rig.get_bone_global_pose(socket_node.bone_idx)
	item.transform = bone.affine_inverse()*Transform3D(axes,grip)

func pose(_armed: bool, guard: bool, data: Pose) -> void:
	var p := data as HeroPose
	hammer.visible = not p.heavy
	maul.visible = p.heavy
	if shield:
		shield.visible = hammer.visible
	var right := joint("RightHand").origin+p.offset(-1)
	var left := joint("LeftHand").origin+p.offset(1)
	var item := maul if p.heavy else hammer
	var axes := p.haft
	var grip := right
	if hero == "Durgan":
		# The axe's upper marker is in the right hand, its lower pivot in the left.
		axes *= Basis(Vector3.UP,lerpf(.35,PI/2,p.draw) if p.heavy else PI/2)
		if p.heavy:
			grip = right-axes*marker.position
		else:
			attach(shield,p.shield,left+p.shield.z*.035)
	elif hero == "Nyssara":
		second_blade.visible = p.heavy
		attach(second_blade if p.heavy else shield,p.shield,left)
	elif not p.heavy and hero == "Kael":
		axes = p.shield*Basis(Vector3.UP,PI/2)
		grip = left
		draw_bow(p,axes.inverse()*(right-left))
	elif not p.heavy:
		crystal.scale = Vector3(.055,.105,.055)*(1+.5*p.draw)
	attach(item,axes,grip)
	if p.two_hands:
		palm_gap = left.distance_to(grip if hero=="Durgan" else grip+axes*marker.position)
	var trail := sweep if p.heavy else arc
	arc.hide()
	sweep.hide()
	second_arc.hide()
	if not guard and p.swing >= .78 and p.swing <= 1.39 and (hero in ["Durgan","Nyssara"] or p.heavy):
		trail.visible = not p.left_attack
		# Arc meshes face -Z. Express their sweep in the blade frame.
		trail.basis = axes.inverse()*p.haft*Basis(Vector3.RIGHT,PI/2)*Basis(Vector3.BACK,[0.0,PI,PI/2][p.combo])
		if hero == "Nyssara" and p.combo != 0:
			second_arc.visible = true
			second_arc.transform = Transform3D(p.shield*Basis(Vector3.RIGHT,PI/2)*Basis(Vector3.BACK,PI),left)
			second_arc.scale = Vector3.ONE*(1.8 if p.heavy else 1.0)

func draw_bow(p: HeroPose, fingers: Vector3) -> void:
	var pull := smoothstep(.08,.58,p.swing)-smoothstep(.93,1.05,p.swing)
	var nock := Vector3(.16,0,0).lerp(fingers,pull)
	for i in 2:
		var tip := Vector3(.16,.67 if i==0 else -.67,0)
		segment(strings[i],nock,tip,.006)
	arrow.visible = p.swing > .08 and p.swing < 1
	segment(arrow,nock,Vector3(-.25,0,.028),.015)

func segment(mesh: MeshInstance3D, start: Vector3, end: Vector3, width: float) -> void:
	mesh.position = (start+end)*.5
	mesh.basis = Basis(Quaternion(Vector3.UP,start.direction_to(end)))
	mesh.scale = Vector3(width,start.distance_to(end),width)
