extends "res://game/session.gd"

# Archived combat and checkpoint scenarios, loaded only by tests.
const Dungeon = preload("res://game/dungeon.gd")
var benchmark := false
var dungeon := Dungeon.new()
var scenery := preload("res://art/greyhaven.gd").new()
@export_range(.8, 2.0) var interaction_radius := 1.65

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
	$HUD.current_room = dungeon.room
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
	if $LocalInput.restart and $LocalInput.choice < 0:
		var local: Fighter = party[LOCAL_SLOT].hero
		if local.hp <= 0 and dungeon.room != Dungeon.Room.CELLAR:
			get_tree().set_meta("retry_sluice", {"route": dungeon, "secondary": local.secondary})
	elif dungeon.finished and $LocalInput.choice < 0:
		return
	super.simulate(dt)
	if not is_inside_tree():
		return
	update_cutaway()
	if benchmark and dungeon.room == Dungeon.Room.SLUICE:
		$HUD.show_benchmark(scenery.detailed)
