extends RefCounted

static func part(parent: Node3D, pos: Vector3, size: Vector3, tint: String, sides := 0, glow := false) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	if sides:
		var cylinder := CylinderMesh.new()
		cylinder.radial_segments = sides
		cylinder.height = 1.0
		cylinder.rings = 1
		piece.mesh = cylinder
	else:
		piece.mesh = BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(tint)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if glow else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	piece.material_override = mat
	piece.scale = size
	piece.position = pos
	parent.add_child(piece)
	return piece

static func solid(parent: Node3D, pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 5 # World geometry also blocks blinks.
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	body.add_child(collider)
	body.position = pos
	parent.add_child(body)
