extends Node3D

const S = preload("../art/shapes.gd")
const HEIGHT := 1.12
var shooter: CharacterBody3D
var remaining: float
var speed: float
var power: int

static func origin_for(source: CharacterBody3D) -> Vector3:
	return source.global_position + Vector3.UP * HEIGHT

static func trace(world: World3D, start: Vector3, end: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(start, end, 1)
	return world.direct_space_state.intersect_ray(query)

static func is_enemy(target: Object) -> bool:
	return target.has_method("receive_strike") and target.hostile and target.hp > 0

func launch(source: CharacterBody3D, mage: bool) -> void:
	shooter = source
	power = source.power
	remaining = source.rules.shot_range
	speed = source.rules.bolt_speed if mage else source.rules.arrow_speed
	global_transform = source.global_transform
	global_position = origin_for(source)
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
	var hit := trace(get_world_3d(), global_position, end)
	if hit:
		var target = hit.collider
		if is_enemy(target):
			target.receive_strike(shooter, power, -global_basis.z)
		queue_free()
	else:
		global_position = end
		remaining -= distance
		if remaining <= 0:
			queue_free()
