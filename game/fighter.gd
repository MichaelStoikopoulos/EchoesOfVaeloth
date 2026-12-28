extends CharacterBody3D

const Figure = preload("../art/figure.gd")
var model := Figure.new()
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

func setup(foe: bool, health: int, pace: float, damage: int, distance: float, interval: float, delay: float) -> void:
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
	add_child(model)
	model.build(foe)

func tick(dt: float, command: Dictionary, targets: Array) -> void:
	if hp <= 0:
		return
	hurt = maxf(0,hurt-dt)
	recovery = maxf(0,recovery-dt)
	var aim: Vector2 = command.aim
	if not pending and aim:
		rotation.y = atan2(-aim.x,-aim.y)
	if command.attack and recovery <= 0 and not pending:
		pending = true
		recovery = period
	var move: Vector2 = command.move
	velocity = Vector3(move.x,0,move.y)*speed*(.35 if pending else 1.0)
	move_and_slide()
	var elapsed := period-recovery
	if pending and elapsed >= windup:
		pending = false
		for target in targets:
			var offset: Vector3 = target.position-position
			if target.hp > 0 and offset.length() <= reach and -basis.z.dot(offset.normalized()) >= .5:
				target.take_hit(power)
	var progress := elapsed/(windup*2)
	model.animate(dt,velocity.length(),progress if progress < 1 else -1.0,hurt > 0)

func take_hit(amount: int) -> void:
	hp = maxi(0,hp-amount)
	hurt = .17
	if hp == 0:
		hide()
		collision_layer = 0
		collision_mask = 0
