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
	change_scene_to_file("res://main.tscn")
	await scene_changed
	var room := current_scene
	var hero = room.party[1].hero
	var enemy = room.enemy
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
	for i in 150:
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
	check(hero.hp == 0 and not hero.visible,"lethal damage")
	room.get_node("LocalInput").restart = true
	room.set_physics_process(true)
	await scene_changed
	check(current_scene.party[1].hero.hp == current_scene.player_health,"restart restores health")
	quit(1 if failures else 0)
