extends SceneTree

const DT := 1.0 / 60.0
const AIM = {"aim": Vector2.UP, "move": Vector2.ZERO, "attack": false}
const FIRE = {"aim": Vector2.UP, "move": Vector2.ZERO, "attack": true}
const RUN = {"aim": Vector2.UP, "move": Vector2.RIGHT, "attack": true}
var failures := 0

func check(passed: bool, message: String) -> void:
	if passed:
		print("PASS ", message)
	else:
		failures += 1
		push_error(message)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
	await scene_changed
	check(not current_scene.get_node("HUD").guide.visible, "no ranged guide on Durgan")
	for slot in [1, 2]:
		set_meta("cellar_hero", slot)
		reload_current_scene()
		await scene_changed
		var room := current_scene
		room.set_physics_process(false)
		var hero = room.party[1].hero
		var hud = room.get_node("HUD")
		var guide = hud.guide
		var id: String = room.party[1].hero_name
		var target = room.enemies[0]
		var cost := 8 if slot == 1 else 10
		hero.position = Vector3.ZERO
		target.position = Vector3(0,0,-4)
		await physics_frame
		await physics_frame
		hero.tick(DT,AIM,[])
		hud.refresh(room.party,1,room.enemies,room.camera)
		check(not guide.visible, id+" aiming alone hides the guide")
		hero.tick(DT,FIRE,[])
		hud.refresh(room.party,1,room.enemies,room.camera)
		var contact: Vector2 = room.camera.unproject_position(Vector3(0,1.12,-3.61))
		check(guide.visible and guide.on_target and guide.end.distance_to(contact) < 1, id+" guide ends at the near side of the enemy")
		check(hero.pending and hero.energy == 100, id+" spends nothing during windup")
		for i in 30:
			await physics_frame
			hero.tick(DT,RUN,[])
		hud.refresh(room.party,1,room.enemies,room.camera)
		check(not hero.pending and room.shots.get_child_count() == 0 and hero.energy == 100 and not guide.visible, id+" moving cancels and prevents fire")
		hero.tick(DT,FIRE,[])
		check(not hero.pending and hero.velocity.length() > 0, id+" waits for braking")
		for i in 15:
			await physics_frame
			hero.tick(DT,AIM,[])
		hero.tick(DT,FIRE,[])
		hud.refresh(room.party,1,room.enemies,room.camera)
		var wall: Vector2 = room.camera.unproject_position(hero.position + Vector3(0,1.12,-8))
		check(guide.visible and not guide.on_target and guide.end.distance_to(wall) < 1, id+" guide stops at masonry")
		hero.tick(DT,RUN,[])
		hero.velocity = Vector3.ZERO
		hero.position = Vector3.ZERO
		hero.energy = cost-2
		hero.quiet = 0
		for i in 20:
			await physics_frame
			hero.tick(DT,FIRE,[])
		hud.refresh(room.party,1,room.enemies,room.camera)
		check(not guide.visible and not hero.pending and room.shots.get_child_count() == 0, id+" insufficient resource prevents fire")
		hero.energy = 100
		hero.tick(DT,FIRE,[])
		var redirect := {"aim": Vector2.RIGHT, "move": Vector2.ZERO, "attack": false}
		for i in 25:
			await physics_frame
			hero.tick(DT,redirect,[])
			if room.shots.get_child_count():
				break
		hud.refresh(room.party,1,room.enemies,room.camera)
		check(not guide.visible and hero.recovery > 0, id+" guide disappears on release")
		check(room.shots.get_child_count() == 1 and is_equal_approx(hero.energy,100.0-cost), id+" spends once on release")
		if room.shots.get_child_count():
			var shot = room.shots.get_child(0)
			shot.advance(.5)
			check(target.hp == target.maximum - hero.power, id+" shot follows locked guide despite retargeting")
	quit(1 if failures else 0)
