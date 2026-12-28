extends Node3D

const S = preload("../art/shapes.gd")
var shooter: CharacterBody3D
var remaining: float
var speed: float

func launch(source: CharacterBody3D, mage: bool) -> void:
	shooter = source
	remaining = source.rules.shot_range
	speed = source.rules.bolt_speed if mage else source.rules.arrow_speed
	global_transform = source.global_transform
	global_position.y += 1.12
	if mage:
		S.part(self, Vector3.ZERO, Vector3(.17,.17,.22), "b8fcff", 6, true)
		S.part(self, Vector3(0,0,.24), Vector3(.075,.075,.52), "46bfff", 6, true)
		var light := OmniLight3D.new()
		light.light_color = Color("57cfff")
		light.light_energy = 2
		light.omni_range = 1.6
		add_child(light)
	else:
		S.part(self, Vector3(0,0,.31), Vector3(.038,.038,.62), "edcc85", 0, true)
		S.part(self, Vector3.ZERO, Vector3(.08,.08,.14), "e1ebef")
		S.part(self, Vector3(0,0,.56), Vector3(.09,.03,.16), "aad55c")

# Sweep the whole frame segment to catch thin or close targets.
func advance(dt: float) -> void:
	var distance := minf(remaining, speed*dt)
	var end := global_position - global_basis.z*distance
	var query := PhysicsRayQueryParameters3D.create(global_position, end, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		var target = hit.collider
		if target.has_method("receive_strike") and target.hostile and target.hp > 0:
			target.receive_strike(shooter)
		queue_free()
	else:
		global_position = end
		remaining -= distance
		if remaining <= 0:
			queue_free()
