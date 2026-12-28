extends CharacterBody3D

signal impact(point: Vector3, caption: String, tint: Color, strong: bool)

const Rules = preload("combat_rules.gd")
const Figure = preload("../art/figure.gd")
const Durgan = preload("../art/durgan.gd")
var model: Figure
var rules: Rules
var hostile: bool
var alert := false
var blocking := false
var guard_time := 0.0
var stagger := 0.0
var shove := Vector3.ZERO
var rage := 0.0
var quiet := 0.0
var combo := 0
var chain_time := 0.0
var buffered := 0.0
var held := false
var strike_yaw := 0.0
var swing_delay := 0.0
var hp: int
var maximum: int
var speed: float
var power: int
var reach: float
var period: float
var windup: float
var recovery := 0.0
var pending := false
var hurt := 0.0

func setup(foe: bool, health: int, pace: float, damage: int, distance: float, interval: float, delay: float, tuning: Rules) -> void:
	rules = tuning
	hostile = foe
	hp = health
	maximum = health
	speed = pace
	power = damage
	reach = distance
	period = interval
	windup = delay
	motion_mode = MOTION_MODE_FLOATING
	var collider := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = .39
	shape.height = 1.3
	collider.shape = shape
	collider.position.y = .65
	add_child(collider)
	model = Figure.new() if foe else Durgan.new()
	add_child(model)
	model.build()
	if foe:
		model.telegraph(reach)

func tick(dt: float, command: Dictionary, targets: Array) -> void:
	if hp <= 0:
		return
	hurt = maxf(0, hurt - dt)
	stagger = maxf(0, stagger - dt)
	recovery = maxf(0, recovery - dt)
	chain_time = maxf(0, chain_time - dt)
	buffered = maxf(0, buffered - dt)
	quiet += dt
	if quiet > rules.decay_delay:
		rage = maxf(0, rage - rules.decay_rate * dt)

	var aim: Vector2 = command.aim
	if pending and not hostile:
		rotation.y = rotate_toward(rotation.y, strike_yaw, PI * dt / swing_delay)
	elif not pending and stagger <= 0 and aim:
		var step := rules.turn_speed * dt * float(command.get("turn", 1.0))
		rotation.y = rotate_toward(rotation.y, atan2(-aim.x, -aim.y), step)

	var guard: bool = command.get("block", false) and not pending and stagger <= 0
	guard_time = guard_time + dt if guard and blocking else 0.0
	blocking = guard
	if blocking or stagger > 0:
		buffered = 0
	elif command.attack and not held and not hostile:
		buffered = rules.tap_buffer
	held = command.attack
	if (held or buffered > 0) and not blocking and stagger <= 0 and recovery <= 0 and not pending:
		combo = 1 if hostile or chain_time <= 0 else combo % 3 + 1
		chain_time = rules.combo_timeout
		buffered = 0
		pending = true
		strike_yaw = atan2(-aim.x, -aim.y) if aim else rotation.y
		swing_delay = clampf(windup * (1.4 if combo == 3 else 1.0), .01, period)
		if hostile:
			rotation.y = strike_yaw
			velocity = Vector3.ZERO
		recovery = period

	var elapsed := period - recovery
	var move: Vector2 = command.move
	var pace := speed
	if stagger > 0 or (hostile and recovery > 0):
		pace = 0
	elif blocking:
		pace *= rules.guard_speed_factor
	elif pending or elapsed < swing_delay * 1.6:
		pace *= rules.swing_speed_factor
	var desired := Vector3(move.x, 0, move.y) * pace
	var rate := rules.acceleration if desired else rules.braking
	if stagger > 0:
		velocity = shove
		shove = shove.move_toward(Vector3.ZERO, dt * 23)
	else:
		velocity = velocity.move_toward(desired, rate * dt)
	move_and_slide()

	if pending and elapsed >= swing_delay:
		pending = false
		for target in targets:
			var offset: Vector3 = target.position - position
			if target.hp > 0 and offset.length() <= reach and -basis.z.dot(offset.normalized()) >= .5:
				target.receive_strike(self)
	var progress := elapsed / maxf(swing_delay, .001)
	model.animate(dt, basis.inverse() * get_real_velocity(), progress if progress < 2 and stagger <= 0 else -1.0,
		hurt > 0, blocking, stagger > 0, combo)

func earn(amount: float) -> void:
	quiet = 0
	rage = minf(rules.rage_limit, rage + amount)

func interrupt(duration: float, direction: Vector3) -> void:
	pending = false
	stagger = duration
	shove = direction * rules.knockback
	recovery = duration
	swing_delay = 0
	model.cancel_swing()

func receive_strike(attacker: CharacterBody3D) -> void:
	var toward := position.direction_to(attacker.position)
	var front := -basis.z.dot(toward) >= cos(deg_to_rad(rules.guard_arc * .5))
	var point := position + Vector3.UP + toward * .38
	if blocking and front:
		earn(rules.block_reward)
		var perfect := guard_time <= rules.perfect_window
		if perfect:
			attacker.interrupt(rules.parry_stagger, toward)
		impact.emit(point, "PERFECT" if perfect else "BLOCK", Color("86e6ff"), perfect)
		return

	var heavy: bool = attacker.combo == 3
	var damage := roundi(attacker.power * (rules.heavy_multiplier if heavy else 1.0))
	take_hit(damage)
	if hostile:
		attacker.earn(rules.heavy_reward if heavy else 0)
		if hp == 0:
			attacker.earn(rules.kill_reward)
		elif heavy:
			interrupt(rules.heavy_stagger, -toward)
	var tint := Color("ffcd60") if heavy else Color("fff3dc")
	impact.emit(point, str(damage), tint if hostile else Color("ff735b"), heavy or hp == 0)

func take_hit(amount: int) -> void:
	if hp <= 0:
		return
	hp = maxi(0, hp - amount)
	hurt = .13
	if not hostile:
		earn(rules.hurt_reward)
	if hp == 0:
		pending = false
		collision_layer = 0
		collision_mask = 0
		model.fall()
