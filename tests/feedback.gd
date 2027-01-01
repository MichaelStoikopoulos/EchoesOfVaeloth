extends SceneTree

const DT := 1.0/60
var failures := 0
var cues := []

func check(ok: bool, label: String) -> void:
	if ok:
		print("PASS ", label)
	else:
		push_error(label)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	change_scene_to_file("res://tests/fixtures/encounter.tscn")
	await scene_changed
	var room := current_scene
	room.set_physics_process(false)
	var hero = room.party[1].hero
	var enemy = room.enemies[0]
	var feedback = room.get_node("Feedback")
	var camera: Camera3D = room.camera
	var original := camera.transform
	enemy.position = hero.position + Vector3.FORWARD
	enemy.rotation.y = PI/2
	enemy.hp = 500
	var still := {"attack":false, "move":Vector2.ZERO, "aim":Vector2.ZERO}
	enemy.receive_strike(hero)
	enemy.tick(DT, still, [])
	check(enemy.model.rotation.z < -.15 and enemy.stagger == 0, "side hit leans away without interrupting")
	check(feedback.shake_left == 0, "light hit leaves camera steady")
	enemy.receive_strike(hero, 5, Vector3.BACK)
	enemy.tick(DT, still, [])
	check(enemy.model.rotation.z > .15, "projectile uses its flight direction")
	for i in 18:
		enemy.tick(DT, still, [])
	check(is_zero_approx(enemy.model.rotation.z), "recoil settles")
	hero.rotation.y = 0
	hero.blocking = true
	hero.receive_strike(enemy)
	hero.blocking = false
	check(enemy.stagger > 0 and feedback.shake_left > 0, "perfect block triggers stagger and shake")
	feedback.shake(camera, DT)
	check(camera.h_offset != 0 and camera.transform == original, "shake preserves camera orientation and framing")
	feedback.shake(camera, .3)
	check(camera.h_offset == 0 and camera.v_offset == 0, "shake fully resets")
	feedback.shake_metres = 0
	var pad := Pad.new()
	root.add_child(pad)
	feedback.contact(&"hit", Vector3.ZERO, pad)
	var light: Vector3 = pad.pulse
	feedback.contact(&"clash", Vector3.ZERO, pad)
	check(pad.pulse.x > light.x, "guard has sharper vibration")
	feedback.contact(&"parry", Vector3.ZERO, pad)
	check(pad.pulse.y > light.y and pad.pulse.z > light.z, "perfect guard has longer stronger vibration")
	feedback.shake(camera, DT)
	check(camera.h_offset == 0 and camera.v_offset == 0, "shake can be disabled")
	pad.pulse = Vector3.ZERO
	feedback.vibration = 0
	feedback.contact(&"heavy", Vector3.ZERO, pad)
	check(pad.pulse == Vector3.ZERO, "vibration can be disabled")
	var valid := true
	var varied := true
	for cue in feedback.CUES:
		var takes: Array = feedback.CUES[cue]
		valid = valid and takes.size() == 3
		for stream in takes:
			valid = valid and stream.get_length() > 0
		var previous: AudioStream
		for i in 16:
			var current: AudioStream = feedback.next_take(cue)
			varied = varied and current in takes and current != previous
			previous = current
	check(feedback.CUES.size() == 10 and valid, "ten audio cues with three playable takes each")
	check(varied, "successive sounds use different takes")
	hero.sound.connect(func(cue, _point, _pitch): cues.append(cue))
	var walk := still.duplicate()
	walk.move = Vector2.LEFT
	for i in 72:
		hero.tick(DT, walk, [])
	var alternating := cues.size() >= 3
	for i in cues.size():
		alternating = alternating and cues[i] in [&"step_left", &"step_right"] and (i == 0 or cues[i] != cues[i-1])
	check(alternating, "movement alternates left and right foot recordings")
	var hit := still.duplicate()
	hit.attack = true
	hero.tick(DT, hit, [])
	for i in 14:
		if not hero.pending:
			break
		hero.tick(DT, still, [])
	check(cues.count(&"swing") == 1, "one swing sound on a miss")
	var pose = hero.model.driver.combat
	var contact: Basis = pose.haft
	var guard := still.duplicate()
	guard.block = true
	hero.tick(DT, guard, [])
	check(hero.blocking and contact.y.dot(pose.haft.y) > .7, "guard takes effect immediately while grip blends")
	quit(1 if failures else 0)

class Pad extends Node:
	var pulse := Vector3.ZERO

	func rumble(weak: float, strong: float, seconds: float) -> void:
		pulse = Vector3(weak, strong, seconds)
