extends CharacterBody3D

signal fired(source: CharacterBody3D, mage: bool)
signal impact(point: Vector3, caption: String, tint: Color, strong: bool, kind: StringName, attacker: Node)
signal sound(cue: StringName, point: Vector3, pitch: float)

const Rules = preload("combat_rules.gd")
const Figure = preload("../art/figure.gd")
const Ironhand = preload("../art/ironhand/model.gd")
const Durgan = preload("../art/durgan.gd")
var rogue := false
var shadow_recovery := 0.0
const Articulated = preload("../art/articulated.gd")
var classic_durgan := false
var uses_energy := false
var secondary := false
var swap_queued := false
var primary: Dictionary
var ranged := false
var fire_mode := false
var mage := false
var energy := 0.0
var evade_left := 0.0
var evade_direction := Vector3.ZERO
var defending := false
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
# Blender clip 1 cuts left, clip 2 cuts right. Keep the current clip
# through recovery even when the contact check resets the next strike.
var swing_clip := 0
var chain_time := 0.0
var buffered := 0.0
var held := false
var moving := false
var strike_yaw := 0.0
var swing_delay := 0.0
var hp: int
var maximum: int
var speed: float
var power: int
var reach: float
var two_handed := false
var period: float
var windup: float
var recovery := 0.0
var pending := false
var step_distance := 0.0
var next_step_left := true
var swing_sounded := false
var hurt := 0.0

func setup(foe: bool, health: int, pace: float, damage: int, distance: float, interval: float, delay: float, tuning: Rules, hero_name := "Durgan") -> void:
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
	collider.name = "Body"
	var shape := CylinderShape3D.new()
	shape.radius = .39
	shape.height = 1.3
	collider.shape = shape
	collider.position.y = .65
	add_child(collider)
	if not foe:
		# Projectiles sweep layer 1 (stone and hostiles), never party members.
		collision_layer = 2
		collision_mask = 3
	else:
		collision_mask = 3
	rogue = hero_name == "Nyssara"
	mage = hero_name == "Elyndra"
	uses_energy = not foe and (mage or hero_name == "Kael")
	ranged = uses_energy
	primary = {"power": power, "reach": reach, "period": period, "windup": windup}
	if ranged or rogue:
		energy = rules.pool_size if ranged else 0.0
		model = Ironhand.create(hero_name)
	elif foe:
		model = preload("../art/goblin.gd").new() if hero_name == "Goblin" else Figure.new()
	elif classic_durgan or "--classic-durgan" in OS.get_cmdline_user_args():
		model = Durgan.new()
	else:
		model = Ironhand.create()
	add_child(model)
	model.build()

func can_swap() -> bool:
	return not hostile and not pending and evade_left <= 0

func swap_weapon() -> void:
	fire_mode = false
	swap_queued = false
	secondary = not secondary
	two_handed = false
	ranged = uses_energy and not secondary
	# Keep the remaining cooldown in seconds, independent of the new cadence.
	swing_clip = 0
	chain_time = 0
	buffered = 0
	swing_delay = 0
	if not secondary:
		power = primary.power
		reach = primary.reach
		period = primary.period
		windup = primary.windup
	elif rogue:
		power = rules.blades_damage
		reach = rules.blades_reach
		period = rules.blades_interval
		windup = rules.blades_windup
	elif mage:
		power = rules.sword_damage
		reach = rules.sword_reach
		period = rules.sword_interval
		windup = rules.sword_windup
	elif uses_energy:
		two_handed = true
		power = rules.greatsword_damage
		reach = rules.greatsword_reach
		period = rules.greatsword_interval
		windup = rules.greatsword_windup
	else:
		two_handed = true
		power = rules.maul_damage
		reach = rules.maul_reach
		period = rules.maul_interval
		windup = rules.maul_windup
	(model as Articulated).equip_secondary(secondary)

func shot_cost() -> int:
	return rules.bolt_cost if mage else rules.arrow_cost

func can_shoot() -> bool:
	return not moving and velocity.is_zero_approx() and energy >= shot_cost() and evade_left <= 0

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
	moving = not command.move.is_zero_approx()
	var aiming: bool = command.get("fire_mode",false)
	if ranged and pending and (moving or (fire_mode and not aiming)):
		# Leaving aim or moving cancels an unreleased shot without spending energy.
		pending = false
		recovery = 0
		swing_delay = 0
	if not hostile and command.get("swap", false):
		swap_queued = not swap_queued
	if swap_queued and can_swap():
		swap_weapon()
	var was_aiming := fire_mode
	fire_mode = ranged and aiming and evade_left <= 0 and stagger <= 0
	if fire_mode:
		moving = false
		velocity = Vector3.ZERO
		if not pending:
			if aim:
				strike_yaw = atan2(-aim.x,-aim.y)
			elif not was_aiming:
				strike_yaw = rotation.y
	if pending and not hostile:
		rotation.y = rotate_toward(rotation.y, strike_yaw, PI * dt / swing_delay)
	elif not pending and stagger <= 0 and (aim or fire_mode):
		var step := rules.turn_speed * dt * float(command.get("turn", 1.0))
		rotation.y = rotate_toward(rotation.y, strike_yaw if fire_mode else atan2(-aim.x,-aim.y), step)

	var pressed: bool = command.get("block", false)
	if uses_energy or rogue:
		if rogue:
			shadow_recovery = maxf(0,shadow_recovery-dt)
		else:
			recover_energy(dt)
		if pressed and not defending and not pending and evade_left <= 0:
			start_evade(command.move, aim)
		defending = pressed
		if evade_left > 0:
			evade(dt)
			return
	var guard: bool = pressed and not uses_energy and not rogue and not pending and stagger <= 0
	guard_time = guard_time + dt if guard and blocking else 0.0
	blocking = guard
	var ranged_blocked := ranged and (not can_shoot() or (command.has("fire_mode") and not fire_mode))
	if blocking or stagger > 0 or ranged_blocked:
		buffered = 0
	elif command.attack and not held and not hostile:
		buffered = rules.tap_buffer
	held = command.attack
	if (held or buffered > 0) and not ranged_blocked and not blocking and stagger <= 0 and recovery <= 0 and not pending:
		swing_clip = 2 if chain_time > 0 and swing_clip == 1 and not ranged and not hostile else 1
		chain_time = 0
		buffered = 0
		pending = true
		swing_sounded = false
		if not fire_mode:
			strike_yaw = atan2(-aim.x, -aim.y) if aim else rotation.y
		swing_delay = clampf(windup, .01, period)
		if hostile:
			rotation.y = strike_yaw
			velocity = Vector3.ZERO
		recovery = period

	var elapsed := maxf(0, period - recovery)
	var move: Vector2 = command.move
	var pace := speed
	if stagger > 0 or (hostile and recovery > 0):
		pace = 0
	elif pending or elapsed < swing_delay * 1.6:
		pace *= rules.swing_speed_factor
	# Both guards and ranged aim allow pivoting but no translation.
	if blocking or fire_mode:
		move = Vector2.ZERO
		moving = false
		velocity = Vector3.ZERO
	var desired := Vector3(move.x, 0, move.y) * pace
	var rate := rules.acceleration if desired else rules.braking
	if stagger > 0:
		velocity = shove
		shove = shove.move_toward(Vector3.ZERO, dt * 23)
	else:
		velocity = velocity.move_toward(desired, rate * dt)
	move_and_slide()

	var synced_steps: bool = model is Ironhand and model.stride_style != null
	if not synced_steps and stagger <= 0 and not get_real_velocity().is_zero_approx():
		step_distance += get_position_delta().length()
		var stride := .93 if not hostile else .79
		if step_distance >= stride:
			step_distance = fmod(step_distance, stride)
			sound.emit(&"step_left" if next_step_left else &"step_right", global_position, 1.0)
			next_step_left = not next_step_left
	if pending and not ranged and not swing_sounded and elapsed >= swing_delay * .52:
		swing_sounded = true
		sound.emit(&"swing", global_position + Vector3.UP, .78 if hostile else 1.0)
	if pending and elapsed >= swing_delay:
		pending = false
		if ranged:
			if can_shoot():
				rotation.y = strike_yaw
				energy -= shot_cost()
				quiet = 0
				fired.emit(self, mage)
		else:
			strike(targets)
	var progress := elapsed / swing_delay if swing_delay > 0 else -1.0
	if model is Ironhand:
		model.aiming = fire_mode or (ranged and pending)
	model.animate(dt, basis.inverse() * get_real_velocity(), progress if progress < 2 and stagger <= 0 else -1.0,
		hurt > 0, blocking, stagger > 0, swing_clip)
	if synced_steps and model.stride_style.landed:
		var left_landed: bool = model.stride_style.cycle < .5
		sound.emit(&"step_left" if left_landed else &"step_right", global_position, 1.0)

func strike(targets: Array) -> void:
	var arc := rules.two_hand_arc if two_handed else rules.one_hand_arc
	if hostile:
		arc = rules.enemy_arc
	var threshold := cos(deg_to_rad(arc * .5))
	var landed := false
	var primary_target: CharacterBody3D
	var best_aim := -INF
	var best_distance := INF
	for target in targets:
		var offset: Vector3 = target.position - position
		var distance := offset.length()
		if target.hp <= 0 or distance > reach or is_zero_approx(distance):
			continue
		var alignment := -basis.z.dot(offset / distance)
		if alignment < threshold and not is_equal_approx(alignment, threshold):
			continue
		if two_handed:
			if target.receive_strike(self):
				landed = true
			continue
		# Commit to one target, even if it blocks or evades the blow.
		var tied := is_equal_approx(alignment, best_aim)
		if (tied and distance < best_distance) or (not tied and alignment > best_aim):
			primary_target = target
			best_aim = alignment
			best_distance = distance
	if primary_target:
		landed = primary_target.receive_strike(self)
	if landed and not hostile and stagger <= 0:
		chain_time = rules.combo_timeout

func recover_energy(dt: float) -> void:
	if mage or quiet >= rules.stamina_delay:
		var rate := rules.mana_rate if mage else rules.stamina_rate
		energy = minf(rules.pool_size, energy + dt*rate)

func start_evade(move: Vector2, aim: Vector2) -> void:
	var cost := rules.blink_cost if mage else rules.roll_cost
	if rogue:
		if shadow_recovery > 0:
			return
		cost = 0.0
	if energy < cost:
		return
	var heading := move if move else aim
	evade_direction = Vector3(heading.x,0,heading.y).normalized() if heading else -basis.z
	if mage or rogue:
		# Sweep the cylinder against walls only. Shorten the path until the
		# destination also clears enemies, without crossing a closed gate.
		var path := evade_direction * (rules.shadow_distance if rogue else rules.blink_distance)
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = $Body.shape
		query.transform = $Body.global_transform
		# Keep the horizontal clearance test above the touching floor.
		query.transform.origin.y += .01
		query.motion = path
		query.collision_mask = 4
		query.margin = .002
		path *= get_world_3d().direct_space_state.cast_motion(query)[0]
		var start := query.transform.origin
		query.motion = Vector3.ZERO
		query.collision_mask = collision_mask
		query.exclude = [get_rid()]
		query.margin = 0
		while path.length() > .1:
			query.transform.origin = start + path
			if get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty():
				break
			path = path.move_toward(Vector3.ZERO, .15)
		if path.length() <= .1:
			return
		if rogue:
			shadow_recovery = rules.shadow_cooldown
		var tint := Color("bd4382") if rogue else Color("78dcff")
		impact.emit(position + Vector3.UP*.5, "", tint, false, &"shadow" if rogue else &"blink", self)
		position += path
		impact.emit(position + Vector3.UP*.5, "", tint, false, &"shadow" if rogue else &"blink", self)
		evade_left = .16
	else:
		evade_left = rules.roll_time
	energy -= cost
	quiet = 0
	buffered = 0
	swing_delay = 0

func evade(dt: float) -> void:
	var duration := .16 if mage or rogue else rules.roll_time
	evade_left = maxf(0, evade_left - dt)
	velocity = Vector3.ZERO if mage or rogue else evade_direction * rules.roll_distance / duration
	move_and_slide()
	velocity = Vector3.ZERO
	model.animate(dt,Vector3.ZERO,-1,false,false,false,0)
	model.evade(1 - evade_left/duration, basis.inverse()*evade_direction)

func reward_strike(killed: bool, projectile: bool) -> void:
	if mage:
		energy = minf(rules.pool_size, energy + (rules.mana_per_hit if projectile or ranged else rules.mana_per_sword_hit))
	elif not uses_energy and not rogue:
		earn(rules.kill_reward if killed else 0)

func earn(amount: float) -> void:
	quiet = 0
	rage = minf(rules.rage_limit, rage + amount)

func interrupt(duration: float, direction: Vector3) -> void:
	fire_mode = false
	pending = false
	chain_time = 0
	stagger = duration
	shove = direction * rules.knockback
	recovery = duration
	swing_delay = 0
	model.cancel_swing()

func receive_strike(attacker: CharacterBody3D, shot_power := -1, flight := Vector3.ZERO) -> bool:
	if hp <= 0 or evade_left > 0:
		return false
	var toward := -flight if flight else position.direction_to(attacker.position)
	var front := -basis.z.dot(toward) >= cos(deg_to_rad(rules.guard_arc * .5))
	var point := position + Vector3.UP + toward * .38
	if blocking and front:
		earn(rules.block_reward)
		var perfect := guard_time <= rules.perfect_window
		if perfect:
			attacker.interrupt(rules.parry_stagger, toward)
			attacker.model.recoil(attacker.basis.inverse() * toward, true)
		elif secondary:
			var loss := roundi(attacker.power * rules.damage_through_guard)
			if loss > 0:
				take_hit(loss)
				impact.emit(point, "BLOCK -%d" % loss, Color("ffcd60"), false, &"clash", attacker)
				return false
		impact.emit(point, "PERFECT" if perfect else "BLOCK", Color("86e6ff"), perfect, &"parry" if perfect else &"clash", attacker)
		return false

	var projectile := shot_power >= 0
	var damage: int = shot_power if projectile else attacker.power
	take_hit(damage)
	if hostile:
		attacker.reward_strike(hp == 0, projectile)
		if hp > 0:
			model.recoil(basis.inverse() * -toward, false)
	var kind := &"hit"
	if projectile:
		kind = &"arcane" if attacker.mage else &"arrow"
	impact.emit(point, str(damage), Color("fff3dc") if hostile else Color("ff735b"), hp == 0, kind, attacker)
	return damage > 0

func take_hit(amount: int) -> void:
	if hp <= 0:
		return
	hp = maxi(0, hp - amount)
	hurt = .13
	if not hostile and not uses_energy and not rogue:
		earn(rules.hurt_reward)
	if hp == 0:
		pending = false
		collision_layer = 0
		collision_mask = 0
		model.fall()
