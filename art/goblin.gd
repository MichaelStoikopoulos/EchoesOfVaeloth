extends "figure.gd"

const CLIPS = preload("motion/Goblin.tres")
var player := AnimationPlayer.new()
var body := preload("preview/mobs/Goblin_Base.glb").instantiate()

func build() -> void:
	body.rotation.y = PI
	body.scale = Vector3.ONE*1.65
	add_child(body)
	body.add_child(player)
	player.add_animation_library("", CLIPS)
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	player.play("Idle")
	player.advance(0)
	prepare_flash()

func animate(dt: float, motion: Vector3, swing: float, hurt: bool, _guard: bool, stunned: bool, _clip: int) -> void:
	set_flash(hurt)
	warning.visible = swing >= 0 and swing < 1 and not stunned
	if swing >= 0 and not stunned:
		recoil_left = 0
		# The baked claw reaches its target halfway through the clip.
		if player.current_animation != "Swipe":
			player.play("Swipe")
		player.seek(swing*.5,true)
		return
	if recoil_left > 0:
		recoil_left = maxf(0,recoil_left-dt)
		player.play("Flinch")
		player.seek(.3*clampf(1-recoil_left/recoil_duration,0,.99),true)
		return
	var moving := motion.length() > .1
	var clip := "Scurry" if moving else "Idle"
	if player.current_animation != clip:
		player.play(clip,.09)
	player.advance(dt * (motion.length()/1.63 if moving else 1.0))

func fall() -> void:
	cancel_swing()
	set_flash(false)
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
	player.play("Fall",.05)
	await player.animation_finished
	await get_tree().create_timer(.7).timeout
	get_parent().hide()
