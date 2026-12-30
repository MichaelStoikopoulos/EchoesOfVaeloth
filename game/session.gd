extends Node3D

const LocalInput = preload("local_input.gd")
const Fighter = preload("fighter.gd")
const Rules = preload("combat_rules.gd")
const Impact = preload("../art/impact.gd")
const Dungeon = preload("dungeon.gd")
var benchmark := false
var dungeon := Dungeon.new()
var scenery := preload("../art/greyhaven.gd").new()
@export_range(.8, 2.0) var interaction_radius := 1.65
const PARTY_LIMIT := 3
const Shot = preload("shot.gd")
const HEROES = ["Durgan", "Kael", "Elyndra", "Nyssara"]
const LOCAL_SLOT := 1

@export var rules: Rules = Rules.new()
@export var damage_numbers := true
@export var hit_pause := .045
@export_range(30,240) var yaw_degrees_per_second := 125.0
var focus := Vector3.ZERO
@export var camera_follow := 6.0
@export_range(3.0, 10.0) var close_size := 5.5
var default_size: float
@export_group("Durgan")
@export var classic_durgan := false
@export var player_health := 100
@export var player_speed := 4.6
@export var player_damage := 24
@export var player_reach := 1.94
@export var player_interval := .5
@export var player_windup := .12
@export_group("Kael")
@export var kael_health := 85
@export var kael_speed := 5.3
@export var bow_damage := 22
@export var bow_interval := .46
@export var bow_draw := .21
@export_group("Elyndra")
@export var elyndra_health := 75
@export var elyndra_speed := 4.7
@export var staff_damage := 33
@export var staff_interval := .66
@export var staff_windup := .26
@export_group("Nyssara")
@export var rogue_health := 80
@export var rogue_speed := 5.6
@export var dagger_damage := 14
@export var dagger_reach := 1.35
@export var dagger_interval := .31
@export var dagger_windup := .10
@export_group("Sentinel")
@export_range(1, 3) var enemy_count := 3
@export var detection_radius := 6.5
@export var enemy_health := 96
@export var enemy_speed := 1.6
@export var enemy_damage := 12
@export var enemy_reach := 1.68
@export var enemy_interval := 1.45
@export var enemy_windup := .39

var party := {}
var shots := Node3D.new()
var selection := 0
var enemies: Array[Fighter] = []
var pause_left := 0.0
@onready var camera: Camera3D = $Camera

func _ready() -> void:
	selection = get_tree().get_meta("cellar_hero", 0)
	add_child(shots)
	add_player(LOCAL_SLOT, $LocalInput, Vector3(-1,0,-1), HEROES[selection])
	add_child(scenery)
	default_size = camera.size
	camera.rotation_degrees = Vector3(-50,45,0)
	if "--sluice" in OS.get_cmdline_user_args() and not get_tree().has_meta("preview_started"):
		get_tree().set_meta("preview_started",true)
		get_tree().set_meta("preview_sluice",true)
	if get_tree().has_meta("preview_sluice"):
		get_tree().remove_meta("preview_sluice")
		benchmark = true
		dungeon.room = Dungeon.Room.SLUICE
		dungeon.mural = true
		dungeon.crank = true
	elif get_tree().has_meta("retry_sluice"):
		var retry: Dictionary = get_tree().get_meta("retry_sluice")
		get_tree().remove_meta("retry_sluice")
		dungeon = retry.route
		dungeon.room = Dungeon.Room.SLUICE
		dungeon.announce("Checkpoint restored")
		if retry.secondary:
			party[LOCAL_SLOT].hero.swap_weapon()
	enter_room()
	$HUD.refresh(party, LOCAL_SLOT, enemies, camera)

func enter_room() -> void:
	for enemy in enemies:
		enemy.queue_free()
	enemies.clear()
	for shot in shots.get_children():
		shot.queue_free()
	var hero: Fighter = party[LOCAL_SLOT].hero
	if dungeon.room == Dungeon.Room.SLUICE:
		hero.position = Vector3(2.25,0,2.25)
		hero.hp = hero.maximum
	elif dungeon.room != Dungeon.Room.CELLAR:
		hero.position = Vector3(1,0,1.8)
	hero.velocity = Vector3.ZERO
	hero.buffered = 0
	for i in mini(enemy_count, Dungeon.SPAWNS[dungeon.room].size()):
		var enemy := Fighter.new()
		enemy.setup(true, enemy_health, enemy_speed, enemy_damage, enemy_reach,
			enemy_interval, enemy_windup, rules)
		enemy.position = Dungeon.SPAWNS[dungeon.room][i]
		enemy.impact.connect(on_impact.bind(enemy))
		enemy.sound.connect($Feedback.play)
		add_child(enemy)
		enemies.append(enemy)
	$Cellar.dungeon_lighting(dungeon.room != Dungeon.Room.SLUICE or scenery.detailed)
	scenery.build(dungeon)
	focus = party_center()
	camera.position = framing()
	update_cutaway()

func navigate(dt: float) -> void:
	var hero: Fighter = party[LOCAL_SLOT].hero
	dungeon.notice_left -= dt
	var pressed: bool = $LocalInput.interact
	$LocalInput.interact = false
	var actions := {}
	if hero.hp > 0 and not enemies.any(func(enemy): return enemy.hp > 0):
		actions = dungeon.actions()
	var nearby := ""
	for action in actions:
		if hero.position.distance_to(actions[action]) <= interaction_radius:
			nearby = action
			break
	if pressed and nearby and not hero.pending and hero.evade_left <= 0:
		var previous := dungeon.room
		dungeon.interact(nearby)
		if previous != dungeon.room:
			enter_room()
		else:
			scenery.build(dungeon)
		actions = dungeon.actions() if enemies.is_empty() else {}
		nearby = ""
	$HUD.route(dungeon,actions,nearby,camera,hero.hp > 0)

func add_player(slot: int, source: Node, spawn: Vector3, hero_name: String) -> void:
	if party.has(slot) or party.size() >= PARTY_LIMIT:
		return
	var hero := Fighter.new()
	match hero_name:
		"Nyssara":
			hero.setup(false, rogue_health, rogue_speed, dagger_damage, dagger_reach, dagger_interval, dagger_windup, rules, hero_name)
		"Kael":
			hero.setup(false, kael_health, kael_speed, bow_damage, rules.shot_range, bow_interval, bow_draw, rules, hero_name)
		"Elyndra":
			hero.setup(false, elyndra_health, elyndra_speed, staff_damage, rules.shot_range, staff_interval, staff_windup, rules, hero_name)
		_:
			hero.classic_durgan = classic_durgan
			hero.setup(false, player_health, player_speed, player_damage, player_reach, player_interval, player_windup, rules)
	hero.fired.connect(on_shot)
	hero.impact.connect(on_impact.bind(hero))
	hero.sound.connect($Feedback.play)
	hero.position = spawn
	add_child(hero)
	party[slot] = {"hero": hero, "source": source, "hero_name": hero_name}

func party_center() -> Vector3:
	var center := Vector3.ZERO
	for player in party.values():
		center += player.hero.position
	return center/party.size()

func rotate_camera(input: float, dt: float) -> void:
	camera.rotation.y = wrapf(camera.rotation.y-deg_to_rad(yaw_degrees_per_second)*input*dt,-PI,PI)
	camera.position = framing()

# Smooth only the focal point. Interpolating the camera position itself would
# drag the party off screen during an orbit.
func framing() -> Vector3:
	var sluice := dungeon.room == Dungeon.Room.SLUICE
	var wide := smoothstep(close_size,default_size,camera.size)
	camera.rotation_degrees.x = -30.0 if sluice else -37.0
	var height := lerpf(1.05,3.8,wide) if sluice else 1.65
	var distance := 22.0 if sluice else 20.0
	return focus + camera.basis.z*distance + Vector3.UP*height

func update_cutaway() -> void:
	var direction := camera.basis.z
	scenery.cutaway(direction)
	if $Cellar.paving.visible:
		for side in $Cellar.sides:
			side.visible = side.basis.z.dot(direction) > 0

func on_shot(source: CharacterBody3D, mage: bool) -> void:
	var shot := Shot.new()
	shots.add_child(shot)
	shot.launch(source, mage)
	$Feedback.play(&"cast" if mage else &"bow", shot.global_position)

func on_impact(point: Vector3, caption: String, tint: Color, strong: bool,
		kind: StringName, attacker: Node, victim: Fighter) -> void:
	for player in party.values():
		if player.source is LocalInput and player.hero in [attacker, victim]:
			$Feedback.contact(kind, point, player.source)
			break
	var effect := Impact.new()
	add_child(effect)
	effect.position = point
	effect.play(caption, tint, strong, damage_numbers, kind)
	pause_left = maxf(pause_left, hit_pause * (1.7 if strong else 1.0))

func pursuit(enemy: Fighter, living: Array) -> Dictionary:
	var nearest := INF
	var direction := Vector2.ZERO
	for hero in living:
		var offset: Vector3 = hero.position - enemy.position
		if offset.length() < nearest:
			nearest = offset.length()
			direction = Vector2(offset.x, offset.z).normalized()
	if nearest <= detection_radius or enemy.hp < enemy.maximum:
		enemy.alert = true
	var advance := enemy.alert and nearest > enemy.reach * .76
	return {
		"aim": direction if enemy.alert else Vector2.ZERO,
		"move": direction if advance else Vector2.ZERO,
		"attack": enemy.alert and nearest <= enemy.reach * .88
	}

func _physics_process(dt: float) -> void:
	camera.h_offset = 0
	camera.v_offset = 0
	simulate(dt)
	if is_inside_tree():
		$Feedback.shake(camera, dt)

func simulate(dt: float) -> void:
	if $LocalInput.preview:
		get_tree().set_meta("preview_sluice",true)
		get_tree().reload_current_scene()
		return
	if $LocalInput.compare:
		$LocalInput.compare = false
		if dungeon.room == Dungeon.Room.SLUICE:
			scenery.detailed = not scenery.detailed
			$Cellar.dungeon_lighting(scenery.detailed)
			scenery.build(dungeon)
			benchmark = true
	if $LocalInput.choice >= 0:
		var next: int = $LocalInput.choice
		if next == LocalInput.CYCLE:
			next = (selection + 1) % HEROES.size()
		get_tree().set_meta("cellar_hero", next)
		get_tree().reload_current_scene()
		return
	if $LocalInput.restart:
		var local: Fighter = party[LOCAL_SLOT].hero
		if local.hp <= 0 and dungeon.room != Dungeon.Room.CELLAR:
			get_tree().set_meta("retry_sluice", {"route": dungeon, "secondary": local.secondary})
		get_tree().reload_current_scene()
		return
	if dungeon.finished:
		return
	if pause_left > 0:
		pause_left -= dt
		return
	rotate_camera($LocalInput.camera_input(),dt)
	var living := []
	for player in party.values():
		var hero: Fighter = player.hero
		if hero.hp > 0:
			if player.source is LocalInput:
				# A simultaneous swap and click aims with the incoming weapon.
				var switching: bool = hero.can_swap() and hero.swap_queued != player.source.swap_requested
				var shooting := hero.ranged
				if switching:
					shooting = hero.uses_energy and hero.secondary
				player.source.ranged_weapon = shooting
			hero.tick(dt, player.source.sample(camera, hero.position), enemies)
			living.append(hero)
	for shot in shots.get_children():
		shot.advance(dt)
	for enemy in enemies:
		if enemy.hp > 0:
			enemy.tick(dt, pursuit(enemy, living), living)
		living = living.filter(func(hero): return hero.hp > 0)
	focus = focus.lerp(party_center(),1-exp(-camera_follow*dt))
	camera.size = lerpf(camera.size, close_size if $LocalInput.close_view else default_size, 1 - exp(-camera_follow * dt))
	camera.position = framing()
	navigate(dt)
	update_cutaway()
	$HUD.refresh(party, LOCAL_SLOT, enemies, camera)
	if benchmark and dungeon.room == Dungeon.Room.SLUICE:
		$HUD.show_benchmark(scenery.detailed)
