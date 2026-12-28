extends "articulated.gd"

var hammer: Node3D
var shield: Node3D
var guard_weight := 0.0

func build() -> void:
	assemble(preload("durgan.glb"))
	hammer = arm.get_node("Hammer")
	shield = left_arm.get_node("LeftForearm/Shield")
	prepare_alternate([hammer, shield], true, false)
	hammer.add_child(trail)
	arc(trail, .71, .91, -.8, .03, Color("ffcd68be"))
	animate(0, Vector3.ZERO, -1, false, false, false, 0)

# Match the weapon's contact pose to the simulation at swing == 1.
# Both horizontal strikes recover in reverse order. The finisher descends vertically.
func animate(dt: float, motion: Vector3, swing: float, hurt: bool, guard: bool, _stunned: bool, combo: int) -> void:
	clock += dt
	var wind := smoothstep(0, .56, swing)
	var connect_weight := smoothstep(.56, 1, swing)
	var follow := smoothstep(1, 1.38, swing)
	var recover := smoothstep(1.38, 2, swing)
	var active := wind - recover
	var side := -1.0 if combo == 2 else 1.0
	var heavy := combo == 3
	var twist := side * (.56 * wind - .69 * connect_weight - .42 * follow + .55 * recover)
	var pitch := 0.0
	if heavy:
		twist *= .38
		pitch = .23 * wind - .43 * connect_weight - .12 * follow + .32 * recover
	guard_weight = move_toward(guard_weight, float(guard), dt * 13)
	var speed := motion.length()
	var planted := heavy and swing >= .45 and swing < 1.4
	if speed > .02:
		direction = motion.normalized()
	if not planted:
		phase = fmod(phase + speed * dt * 5.2, TAU)
	gait = move_toward(gait, 0.0 if planted else minf(speed / 2.4, 1.0), dt * 12)
	var stride := sin(phase) * gait
	var breath := sin(clock * 2.5)
	hips.position.y = .568 + .005 * breath - .032 * guard_weight - .032 * active - .028 * absf(stride)
	hips.rotation.y = twist * .38 - .09 * stride
	for i in 2:
		step_leg(legs[i], 1.0 if i == 0 else -1.0)
	torso.rotation = Vector3(pitch - .1*gait + .018*breath + (.27 if hurt else 0.0),
		twist * .62 + .18 * stride + .31 * guard_weight, -.044 * stride)
	head.rotation = Vector3(.075 - pitch*.7, -twist*.72 - .29*guard_weight, .025*breath)

	if alternate.visible:
		swing_alternate(swing, combo, guard_weight)
		set_flash(hurt)
		return

	# Raise the shield across the centre line, keeping its boss toward the attacker.
	left_arm.rotation.x = .18 + .95*guard_weight + .12*stride
	left_arm.rotation.y = .55*guard_weight - .31*active
	shield.get_parent().rotation.x = -left_arm.rotation.x + .21 * guard_weight
	shield.rotation.y = -.66 - .2*guard_weight
	shield.rotation.x = -.07
	right_arm.rotation.x = .18 - .14*stride + (.91 if heavy else .78)*active
	right_arm.rotation.y = .6*twist - .28*active + .27*guard_weight
	arm.rotation.x = -right_arm.rotation.x
	arm.rotation.y = 0
	hammer.rotation.y = .12 + .26*twist + .31*guard_weight
	var lift := .32 * active
	if heavy:
		lift = 1.48*wind - 1.18*connect_weight - .32*follow + .02*recover
	hammer.rotation.x = -.38 + lift + .035*breath
	trail.visible = swing >= .78 and swing <= 1.39
	trail.rotation.z = PI/2 if heavy else (PI if side > 0 else 0.0)
	set_flash(hurt)
