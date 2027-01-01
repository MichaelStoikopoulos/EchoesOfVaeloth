extends SceneTree

var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
	else:
		print("PASS ",message)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
	await scene_changed
	var room := current_scene
	var hero = room.party[1].hero
	var enemy = room.enemies[0]
	var start: float = hero.position.distance_to(enemy.position)
	for i in 20:
		await physics_frame
	check(hero.position.distance_to(enemy.position) < start,"enemy approaches")
	for i in 220:
		await physics_frame
	check(hero.hp < hero.maximum,"enemy hits player")
	room.set_physics_process(false)
	var toward: Vector3 = (enemy.position-hero.position).normalized()
	var command := {"aim":Vector2(-toward.x,-toward.z),"move":Vector2.ZERO,"attack":true}
	for i in 35:
		await physics_frame
		hero.tick(1.0/60,command,[enemy])
	check(enemy.hp == enemy.maximum,"strike facing away misses")
	command.aim *= -1
	for i in 210:
		await physics_frame
		hero.tick(1.0/60,command,[enemy])
	check(enemy.hp == 0 and not enemy.visible,"held melee defeats sentinel")
	hero.position = Vector3(7,0,0)
	command.move = Vector2.RIGHT
	command.attack = false
	for i in 45:
		await physics_frame
		hero.tick(1.0/60,command,[])
	check(hero.position.x > 7.5 and hero.position.x < 7.65,"wall blocks motion")
	hero.take_hit(hero.maximum)
	check(hero.hp == 0 and hero.collision_layer == 0,"lethal damage")
	room.get_node("LocalInput").restart = true
	room.set_physics_process(true)
	await scene_changed
	check(current_scene.party[1].hero.hp == current_scene.player_health,"restart restores health")
	await physics_frame
	await physics_frame
	var hud = current_scene.get_node("HUD")
	check(hud.rows.size() == 1, "solo HUD has one panel")
	current_scene.set_physics_process(false)
	current_scene.add_player(2, null, Vector3.RIGHT, "Kael")
	current_scene.add_player(3, null, Vector3.LEFT, "Elyndra")
	current_scene.party[2].hero.take_hit(15)
	hud.show_party(current_scene.party, 3)
	var rows = hud.rows
	check(rows[0].get_node("Title").text.begins_with("ELYNDRA") and
		rows[0].position == Vector2(18, 18) and rows[0].size.x > rows[1].size.x,
		"local hero leads in upper left regardless of slot")
	check(rows[1].position.y > rows[0].get_rect().end.y and
		rows[2].position.y > rows[1].get_rect().end.y and
		rows[2].get_node("Health").value == current_scene.kael_health - 15,
		"companions stack below with independent health")
	quit(1 if failures else 0)
