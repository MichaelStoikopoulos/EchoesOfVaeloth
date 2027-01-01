extends SceneTree

const D = preload("../game/dungeon.gd")
var failures := 0
var driver: Explorer

class Explorer extends Node:
	var room
	var goal := Vector3.ZERO
	var fight := false

	func sample(_camera, origin: Vector3) -> Dictionary:
		var delta := goal-origin
		var distance := INF
		if fight:
			for enemy in room.enemies:
				var offset: Vector3 = enemy.position-origin
				if enemy.hp > 0 and offset.length() < distance:
					distance = offset.length()
					delta = offset
		var aim := Vector2(delta.x,delta.z).normalized()
		var stop := distance <= 1.3 or delta.length() < .5 or (fight and distance == INF)
		return {"move": Vector2.ZERO if stop else aim, "aim": aim, "attack": distance < 1.8}

func check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ",message)
	else:
		failures += 1
		push_error(message)

func _initialize() -> void:
	run.call_deferred()

func attach() -> void:
	driver = Explorer.new()
	driver.room = current_scene
	current_scene.add_child(driver)
	current_scene.party[1].source = driver

func fight() -> void:
	driver.fight = true
	for i in 1500:
		await physics_frame
		if not current_scene.enemies.any(func(enemy): return enemy.hp > 0):
			break
		if current_scene.party[1].hero.hp <= 0:
			break
	check(current_scene.party[1].hero.hp > 0 and not current_scene.enemies.any(func(enemy): return enemy.hp > 0),
		D.NAMES[current_scene.dungeon.room]+" cleared through combat")
	driver.fight = false

func walk(point: Vector3) -> void:
	driver.goal = point
	for i in 300:
		await physics_frame
		var hero = current_scene.party[1].hero
		if hero.position.distance_to(point) < 1.1 and hero.evade_left <= 0 and not hero.pending and current_scene.pause_left <= 0:
			return
	check(false,"cannot reach %s from %s" % [point,current_scene.party[1].hero.position])

func use(point: Vector3, pad := false) -> void:
	await walk(point)
	var source = current_scene.get_node("LocalInput")
	if pad:
		var button := InputEventJoypadButton.new()
		button.button_index = JOY_BUTTON_A
		button.device = 0
		button.pressed = true
		source._input(button)
	else:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_E
		key.pressed = true
		source._input(key)
	await physics_frame
	await physics_frame

func retry() -> void:
	current_scene.party[1].hero.take_hit(999)
	await physics_frame
	current_scene.get_node("LocalInput").restart = true
	await scene_changed
	attach()
	var hero = current_scene.party[1].hero
	check(current_scene.dungeon.room == D.Room.SLUICE and hero.hp == hero.maximum,"retry at Sluice with full health")

func run() -> void:
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
	await scene_changed
	attach()
	var route = current_scene.dungeon
	current_scene.get_node("LocalInput").interact = true
	await physics_frame
	await physics_frame
	check(route.room == D.Room.CELLAR,"exit unavailable in combat")
	await fight()
	await use(D.NORTH)
	check(route.room == D.Room.SLUICE and current_scene.enemies.is_empty(),"shrine opens safe junction")
	await walk(Vector3(-3,0,2))
	await use(D.WEST,true)
	check(route.room == D.Room.GALLERY,"controller enters Pump Gallery")
	await fight()
	await use(D.NORTH)
	check(route.mural and not route.crank,"mural recorded")
	await use(D.NORTH)
	check(route.room == D.Room.STORE,"enter Store")
	current_scene.party[1].hero.swap_weapon()
	await retry()
	check(route.mural and not route.crank and current_scene.party[1].hero.secondary,"checkpoint keeps equipment and branch progress")
	current_scene.party[1].hero.swap_weapon()
	await use(D.NORTH)
	check(current_scene.enemies.size() == 3,"failed encounter repopulates")
	await fight()
	await use(D.WEST)
	check(route.mural and route.crank and route.actions().size() == 3,"crank enables wheel")
	await use(D.PLATES[0])
	check(route.step == 1,"first gate drains")
	await use(D.PLATES[2])
	check(route.step == 0 and route.crank and route.mural,"wrong symbol resets only the sequence")
	await use(D.PLATES[0])
	await walk(Vector3(2.5,0,2))
	await use(D.PLATES[1])
	await use(D.PLATES[2])
	check(route.solved(),"correct sequence unlocks Aqueduct")
	await use(D.EAST)
	check(route.room == D.Room.AQUEDUCT,"enter Aqueduct")
	await retry()
	check(route.solved(),"solved gate survives death")
	await use(D.EAST)
	await fight()
	await use(D.NORTH)
	check(route.finished and current_scene.get_node("HUD").result.text.begins_with("SANCTUARY"),"finish at Sanctuary gate")
	current_scene.get_node("LocalInput").restart = true
	await scene_changed
	check(current_scene.dungeon.room == D.Room.CELLAR and not current_scene.dungeon.crank,"new run clears progress")
	var other := D.new()
	other.interact("Shrine  ·  Sluice")
	other.interact("Smugglers’ Store")
	other.interact("Take crank  ·  Return")
	check(other.crank and other.actions().has("Pump Gallery"),"Store first also works")
	quit(1 if failures else 0)
