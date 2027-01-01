extends SceneTree

var failures := 0
const IDLE = {"move":Vector2.ZERO, "aim":Vector2.UP, "attack":false}
const EVADE = {"move":Vector2.RIGHT, "aim":Vector2.UP, "attack":false, "block":true}
const DT = 1.0/60

func check(passed: bool, message: String) -> void:
	if passed:
		print("PASS ",message)
	else:
		push_error(message)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

class Archer extends Node:
	var room
	var retreat := Vector2.ZERO
	func sample(_camera, origin) -> Dictionary:
		var nearest := INF
		var aim := Vector2.ZERO
		for enemy in room.enemies:
			var offset: Vector3 = enemy.position - origin
			if enemy.hp and offset.length() < nearest:
				nearest = offset.length()
				aim = Vector2(offset.x,offset.z).normalized()
		# Reposition between volleys instead of spending every point as it regenerates.
		var hero = room.party[1].hero
		if hero.energy < hero.shot_cost() and not retreat:
			retreat = -aim
		if hero.energy >= 4 * hero.shot_cost():
			retreat = Vector2.ZERO
		return {"move":retreat, "attack":not retreat, "aim":aim}

func select_hero(keycode: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	event.pressed = true
	current_scene.get_node("LocalInput")._input(event)
	current_scene.set_physics_process(true)
	await scene_changed

func run() -> void:
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
	await scene_changed
	for keycode in [KEY_2, KEY_3]:
		await select_hero(keycode)
		var room := current_scene
		var player = room.party[1]
		var hero = player.hero
		var mage: bool = keycode == KEY_3
		var id := "Elyndra" if mage else "Kael"
		check(player.hero_name == id and hero.ranged and hero.mage == mage and
			room.get_node("HUD").rows[0].get_node("Title").text.begins_with(id.to_upper()), "select "+id)
		room.set_physics_process(false)
		await physics_frame
		var start: Vector3 = hero.position
		hero.energy = 0
		hero.tick(DT, EVADE, [])
		check(hero.evade_left == 0 and hero.position.distance_to(start) < .01, id+" cannot evade without resource")
		hero.tick(DT, IDLE, [])
		hero.energy = hero.rules.pool_size
		hero.tick(DT, EVADE, [])
		hero.receive_strike(room.enemies[0])
		check(hero.hp == hero.maximum and hero.energy == (85 if mage else 80), id+" avoids hit and pays defence cost")
		for i in 28:
			await physics_frame
			hero.tick(DT, EVADE, [])
		check(hero.evade_left == 0 and hero.energy < (87 if mage else 81) and hero.position.x > start.x+2, id+" evades once per press")
		for i in 52:
			await physics_frame
			hero.tick(DT, IDLE, [])
		check(hero.energy > (87 if mage else 81), id+" recovers resource")
		hero.position = Vector3(6,0,0)
		for i in 26:
			await physics_frame
			hero.tick(DT, EVADE, [])
		check(hero.position.x <= 7.62 and hero.position.x > 7.4, id+" stops at wall")
		if mage:
			hero.tick(DT, IDLE, [])
			hero.position = Vector3.ZERO
			room.enemies[0].position = Vector3(1.5,0,0)
			await physics_frame
			hero.tick(DT, EVADE, [])
			check(hero.position.x > 3, "blink crosses a sentinel")
			var before: float = hero.energy
			room.enemies[0].receive_strike(hero)
			check(is_equal_approx(hero.energy, before + 1), "staff hit returns one Mana")
		await select_hero(KEY_R)
		check(current_scene.party[1].hero_name == id, id+" persists on restart")
		var driver := Archer.new()
		driver.room = current_scene
		current_scene.add_child(driver)
		current_scene.party[1].source = driver
		var result = current_scene.get_node("HUD").result
		for i in 1200:
			await physics_frame
			if not result.text.is_empty():
				break
		check(result.text.begins_with("CELLAR CLEARED"), id+" clears three sentinels using basic shots")
	var pad := InputEventJoypadButton.new()
	pad.device = 0
	pad.pressed = true
	pad.button_index = JOY_BUTTON_Y
	current_scene.get_node("LocalInput")._input(pad)
	await scene_changed
	check(current_scene.party[1].hero_name == "Nyssara", "gamepad selects Nyssara")
	current_scene.get_node("LocalInput")._input(pad)
	await scene_changed
	check(current_scene.party[1].hero_name == "Durgan", "gamepad cycles back to Durgan")
	quit(1 if failures else 0)
