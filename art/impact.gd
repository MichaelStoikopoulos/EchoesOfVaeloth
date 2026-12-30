extends Node3D

func play(caption: String, tint: Color, strong: bool, numbers: bool, kind: StringName) -> void:
	match kind:
		&"arcane", &"blink":
			burst(Color("6cdfff"), 18, .35, 5, Vector3(.045,.15,.045), 2)
			ripple()
		&"clash", &"parry":
			burst(Color("b4efff"), 25 if strong else 14, .28, 6, Vector3(.024,.19,.024), 9)
		&"shadow":
			burst(tint,18,.3,4,Vector3(.04,.16,.04),3)
		&"arrow":
			burst(Color("dda86b"), 9, .29, 3.6, Vector3(.03,.11,.03), 12)
		_:
			burst(Color("ffbb57"), 24 if strong else 10, .29, 5.2, Vector3(.028,.14,.028), 10)
			if kind == &"heavy":
				burst(Color("766456"), 13, .39, 3.8, Vector3(.08,.07,.095), 18, false)
	var tween := create_tween()
	if not caption.is_empty() and (numbers or not caption.is_valid_int()):
		var label := Label3D.new()
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.text = caption
		label.font_size = 60 if strong else 45
		label.pixel_size = .008
		label.modulate = tint
		label.position.y = .65
		add_child(label)
		tween.tween_property(label,"position:y",2.0,.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(label,"modulate:a",0,.28).set_delay(.34)
	else:
		tween.tween_interval(.4)
	tween.tween_callback(queue_free)

func burst(color: Color, count: int, duration: float, speed: float, size: Vector3, gravity: float, glow := true) -> void:
	var sparks := CPUParticles3D.new()
	sparks.one_shot = true
	sparks.amount = count
	sparks.lifetime = duration
	sparks.explosiveness = 1
	sparks.direction = Vector3.UP
	sparks.spread = 108
	sparks.initial_velocity_min = speed*.36
	sparks.initial_velocity_max = speed
	sparks.gravity = Vector3.DOWN * gravity
	sparks.particle_flag_align_y = true
	sparks.scale_amount_min = .48
	sparks.scale_amount_curve = Curve.new()
	sparks.scale_amount_curve.add_point(Vector2(0,1))
	sparks.scale_amount_curve.add_point(Vector2(1,0))
	var mesh := BoxMesh.new()
	mesh.size = size
	var mat := StandardMaterial3D.new()
	if glow:
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 2
	mat.albedo_color = color
	mesh.material = mat
	sparks.mesh = mesh
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sparks)
	sparks.emitting = true

func ripple() -> void:
	var wave := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.rings = 32
	ring.ring_segments = 6
	ring.inner_radius = .57
	ring.outer_radius = .61
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color("99f7ff")
	ring.material = mat
	wave.mesh = ring
	wave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wave)
	wave.scale = Vector3.ONE*.15
	var tween := create_tween().set_parallel()
	tween.tween_property(wave,"scale",Vector3.ONE*1.35,.27).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(mat,"albedo_color:a",0,.27)
