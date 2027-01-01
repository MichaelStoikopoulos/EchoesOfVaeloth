extends SceneTree

const DT := 1.0 / 60.0
const IDLE = {"move": Vector2.ZERO, "aim": Vector2.ZERO, "attack": false}
const SWING = {"move": Vector2.ZERO, "aim": Vector2.UP, "attack": true}
const GUARD = {"move": Vector2.ZERO, "aim": Vector2.UP, "attack": false, "block": true}
var failures := 0

func check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ", message)
	else:
		failures += 1
		push_error(message)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
	await scene_changed
	var room := current_scene
	room.set_physics_process(false)
	var hero = room.party[1].hero
	var enemy = room.enemies[0]
	var controls := room.get_node("LocalInput")
	var hud := room.get_node("HUD")
	check(room.enemies.size() == 3 and hud.foe_bars.size() == 3, "three sentinels each have health")
	check(controls.response(Vector2(.1, .05), .17, 1.25) == Vector2.ZERO and
		is_equal_approx(controls.response(Vector2.ONE, .17, 1.25).length(), 1), "radial dead zone and capped diagonal")
	hero.position = Vector3.ZERO
	enemy.position = Vector3(0,0,-7)
	check(room.pursuit(enemy, [hero]).move == Vector2.ZERO, "sentinel waits outside detection")
	enemy.position.z = -1.3
	var intent = room.pursuit(enemy, [hero])
	enemy.tick(DT, intent, [hero])
	check(enemy.pending and enemy.model.arm.rotation.y != 0 and hero.hp == 100, "windup telegraphs before damage")
	for i in 20:
		enemy.tick(DT, intent, [hero])
	hero.tick(DT, GUARD, [])
	for i in 5:
		enemy.tick(DT, intent, [hero])
	check(hero.hp == 100 and hero.rage == 3 and enemy.stagger > 0 and not enemy.pending,
		"perfect block staggers and awards Rage")
	check(enemy.position.z < -1.3 and room.pause_left > 0, "parry knockback and impact pause")
	for i in 70:
		hero.tick(DT, GUARD, [])
		enemy.tick(DT, IDLE, [])
	enemy.position.z = -1.3
	hero.receive_strike(enemy)
	check(hero.hp == 100 and hero.rage == 6 and enemy.stagger == 0, "held shield blocks without parry")
	enemy.position.z = 1.3
	hero.receive_strike(enemy)
	check(hero.hp == 88 and hero.rage == 8, "rear hit bypasses shield and grants hurt Rage")
	enemy.position.z = -1.3
	var hits := []
	var clips := []
	for i in 85:
		var before: int = enemy.hp
		hero.tick(DT, SWING, [enemy])
		if before != enemy.hp:
			hits.append(before - enemy.hp)
			clips.append(hero.swing_clip)
	check(hits == [24,24,24] and clips == [1,2,1], "held attacks alternate at base damage")
	check(hero.rage == 8 and enemy.stagger == 0, "third strike has no extra Rage or stagger")
	for i in 70:
		hero.tick(DT, IDLE, [])
	hero.tick(DT, SWING, [enemy])
	for i in 20:
		hero.tick(DT, IDLE, [enemy])
	check(hero.swing_clip == 1 and enemy.hp == 0 and hero.rage == 18, "pause resets swing and normal kill grants ten Rage")
	hud.refresh(room.party, 1, room.enemies, room.camera)
	check(hud.result.text.is_empty() and hud.rows[0].get_node("Rage").value == 18, "HUD tracks Rage and waits for all kills")
	hero.tick(9.0, IDLE, [])
	check(hero.rage == 18, "Rage persists during grace period")
	hero.tick(1.0, IDLE, [])
	check(hero.rage < 18, "Rage decays after ten seconds")
	enemy = room.enemies[1]
	enemy.maximum = 1000
	enemy.hp = enemy.maximum
	enemy.position = Vector3.FORWARD*1.3
	var sequence := []
	for connect in [false,false,false,true,true,true,true,false,true,false,false]:
		while hero.recovery > 0:
			hero.tick(DT, IDLE, [])
		hero.tick(DT, SWING, [enemy])
		sequence.append(hero.model.driver.combat.combo + 1)
		# A target can leave reach between windup and contact.
		enemy.position.z = -1.3 if connect else -5.0
		while hero.pending:
			hero.tick(DT, IDLE, [enemy])
		enemy.position.z = -1.3
	check(sequence == [1,1,1,1,2,1,2,1,1,2,1], "miss resets either swing and contact keeps alternating")
	enemy.evade_left = 1.0
	for i in 45:
		hero.tick(DT, SWING, [enemy])
	check(hero.swing_clip == 1 and hero.chain_time == 0,"evaded attacks never unlock a return slash")
	for foe in room.enemies:
		foe.take_hit(foe.maximum)
	hud.refresh(room.party, 1, room.enemies, room.camera)
	check(hud.result.text.begins_with("CELLAR CLEARED"), "victory on last kill")
	reload_current_scene()
	await scene_changed
	var driver := PracticeDriver.new()
	current_scene.add_child(driver)
	driver.room = current_scene
	current_scene.party[1].source = driver
	var result = current_scene.get_node("HUD").result
	for i in 1200:
		await physics_frame
		if not result.text.is_empty():
			break
	check(result.text.begins_with("CELLAR CLEARED"), "fresh room beatable through movement and attack commands")
	quit(1 if failures else 0)

# Drive only the command interface. Movement, aiming and combat use normal physics.
class PracticeDriver extends Node:
	var room

	func sample(_camera: Camera3D, origin: Vector3) -> Dictionary:
		var nearest := INF
		var aim := Vector2.ZERO
		for enemy in room.enemies:
			var delta: Vector3 = enemy.position - origin
			if enemy.hp > 0 and delta.length() < nearest:
				nearest = delta.length()
				aim = Vector2(delta.x, delta.z).normalized()
		return {"move": aim if nearest > 1.3 else Vector2.ZERO, "aim": aim, "attack": nearest < 1.8}
