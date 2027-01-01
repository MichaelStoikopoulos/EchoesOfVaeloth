extends SceneTree

const DT := 1.0/60
const IDLE = {"aim": Vector2.UP, "move": Vector2.ZERO, "attack": false}
const SWAP = {"aim": Vector2.UP, "move": Vector2.ZERO, "attack": false, "swap": true}
const HIT = {"aim": Vector2.UP, "move": Vector2.ZERO, "attack": true}
const DEFEND = {"aim": Vector2.UP, "move": Vector2.ZERO, "attack": false, "block": true}
var failures := 0

func check(ok: bool, message: String) -> void:
	if ok:
		print("PASS ",message)
	else:
		failures += 1
		push_error(message)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
	await scene_changed
	var source = current_scene.get_node("LocalInput")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_Q
	key.pressed = true
	source._input(key)
	await physics_frame
	await physics_frame
	var dwarf = current_scene.party[1].hero
	check(dwarf.secondary and not dwarf.model.shield.visible, "Q equips the battle axe once")
	var pad := InputEventJoypadMotion.new()
	pad.axis = JOY_AXIS_TRIGGER_LEFT
	pad.axis_value = .8
	pad.device = 1
	source._input(pad)
	await physics_frame
	check(dwarf.secondary, "another controller cannot swap")
	pad.device = 0
	source._input(pad)
	await physics_frame
	await physics_frame
	check(not dwarf.secondary and dwarf.model.shield.visible, "L2 restores the shield")
	for pressure in [.9,.45,.6,1.0]:
		pad.axis_value = pressure
		source._input(pad)
	check(not source.swap_requested,"holding L2 cannot toggle twice")
	pad.axis_value = 0
	source._input(pad)
	pad.axis_value = 1
	source._input(pad)
	check(source.swap_requested,"L2 rearms after release")

	for slot in 3:
		set_meta("cellar_hero",slot)
		reload_current_scene()
		await scene_changed
		var room := current_scene
		room.set_physics_process(false)
		var hero = room.party[1].hero
		var id: String = room.party[1].hero_name
		var target = room.enemies[0]
		var hud = room.get_node("HUD")
		var original: int = hero.power
		hero.position = Vector3.ZERO
		hero.hp -= 10
		hero.rage = 18
		target.position = Vector3.FORWARD*(4 if slot else 1.4)
		await physics_frame
		await physics_frame
		hero.tick(DT,HIT,[target])
		hero.tick(DT,SWAP,[target])
		check(hero.pending and not hero.secondary, id+" commits the first attack")
		for i in 30:
			if not hero.pending:
				break
			hero.tick(DT,IDLE,[target])
		var remaining: float = hero.recovery
		hero.tick(DT,HIT,[target])
		check(hero.secondary and not hero.ranged and not hero.pending and hero.swing_clip == 0
			and is_equal_approx(hero.recovery,remaining-DT),id+" queued swap preserves cooldown")
		check(hero.hp == hero.maximum-10 and hero.rage == 18 and hero.model.alternate.visible,
			id+" keeps health and Rage")
		hud.refresh(room.party,1,room.enemies,room.camera)
		var row = hud.rows[0]
		check(row.get_node("Equipment").text.contains(["BATTLE AXE","GREATSWORD","SWORD"][slot])
			and not hud.guide.visible and absf(row.get_node("Rage").value - (hero.energy if slot else hero.rage)) < .01,
			id+" HUD reflects the active set")
		if slot:
			hero.swing_clip = 2
			room.shots.get_child(0).advance(.5)
			check(is_equal_approx(hero.energy,92 if slot == 1 else 91+DT*2),id+" pays for original shot and receives correct refund")
			hero.swing_clip = 0
		check(target.hp == target.maximum-original and target.stagger == 0,id+" original damage survives swap")
		target.position = Vector3.FORWARD*1.4
		target.hp = 300
		await physics_frame
		for i in 35:
			hero.tick(DT,IDLE,[])
		hero.energy = 0
		hero.quiet = 0
		for i in 25:
			hero.tick(DT,HIT,[target])
			if target.hp < 300:
				check(is_equal_approx(hero.energy,5+(i+1)*DT*2 if slot == 2 else 0),id+" correct melee resource gain")
				break
		var base: int = [39,29,16][slot]
		check(target.hp == 300-base,id+" can swing at zero energy")
		for i in 120:
			hero.tick(DT,HIT,[target])
			if target.hp <= 300-3*base:
				break
		check(target.hp == 300-3*base and target.stagger == 0 and hero.swing_clip == 1,id+" third swing returns left at base damage")
		if slot:
			hero.energy = 60
			hero.tick(DT,DEFEND,[])
			hero.tick(DT,SWAP,[])
			check(hero.evade_left > 0 and hero.secondary and not hero.blocking,id+" evades with sword and defers swap")
			for i in 26:
				hero.tick(DT,IDLE,[])
		else:
			target.stagger = 0
			hero.tick(DT,DEFEND,[])
			hero.receive_strike(target)
			check(hero.hp == 90 and target.stagger > 0,"timed battle axe block parries")
			for i in 15:
				hero.tick(DT,DEFEND,[])
			hero.receive_strike(target)
			check(hero.hp == 84,"sustained battle axe guard halves damage")
			hero.tick(DT,SWAP,[])
		check(not hero.secondary and hero.power == original and hero.ranged == (slot > 0)
			and not hero.model.alternate.visible,id+" restores first weapon set")
	quit(1 if failures else 0)
