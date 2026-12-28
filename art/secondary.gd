extends Node3D

const S = preload("shapes.gd")
const BRASS := "c28c42"
const IRON := "404555"
var length: float

# Local -Z runs from the centre of the grip to the striking end.
func _init(maul: bool, single: bool) -> void:
	length = 1.04 if maul else (.94 if single else 1.29)
	var hilt := .15 if single else .25
	var jewel := "ff922b" if maul else ("72eaff" if single else "98de78")
	S.part(self, Vector3.ZERO, Vector3(.057,.057,hilt*2), "492721")
	for i in range(-3,4):
		S.part(self, Vector3(0,0,i*hilt*.27), Vector3(.061,.061,.012), BRASS)
	S.part(self, Vector3(0,0,hilt), Vector3(.096,.096,.073), BRASS)
	if maul:
		S.part(self, Vector3(0,0,-.55), Vector3(.071,.071,.64), IRON)
		S.part(self, Vector3(0,0,-.85), Vector3(.55,.24,.31), IRON)
		for side in [-1,1]:
			S.part(self, Vector3(side*.22,0,-.85), Vector3(.055,.28,.37), BRASS)
			S.part(self, Vector3(side*.29,0,-.85), Vector3(.09,.26,.34), "8d95a2")
		S.part(self, Vector3(0,0,-.85), Vector3(.20,.26,.20), BRASS).rotation.y = PI/4
		S.part(self, Vector3(0,0,-.85), Vector3(.10,.27,.10), jewel,0,true).rotation.y = PI/4
	else:
		var blade_root := Node3D.new()
		add_child(blade_root)
		blade_root.rotation.z = 1.18
		var width := .085 if single else .14
		var blade := PrismMesh.new()
		blade.size = Vector3(width, length-hilt,.048)
		blade.left_to_right = .5
		var steel := S.part(blade_root, Vector3(0,0,-(length+hilt)*.5), Vector3.ONE, "c4d9e3")
		steel.mesh = blade
		steel.rotation.x = -PI/2
		S.part(blade_root, Vector3(0,0,-hilt-.19), Vector3(.017,.051,.38), jewel,0,true)
		for side in [-1,1]:
			var span := .14 if single else .21
			S.part(blade_root, Vector3(side*span*.5,0,-hilt), Vector3(span,.06,.048), BRASS).rotation.y = side*.24
		S.part(blade_root, Vector3(0,0,-hilt), Vector3(.105,.078,.105), BRASS).rotation.y = PI/4
		S.part(blade_root, Vector3(0,0,-hilt), Vector3(.058,.088,.058), jewel,0,true).rotation.y = PI/4
