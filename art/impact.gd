extends Node3D

func play(caption: String, tint: Color, strong: bool, numbers: bool) -> void:
	var sparks := CPUParticles3D.new()
	sparks.one_shot = true
	sparks.amount = 22 if strong else 10
	sparks.lifetime = .32
	sparks.explosiveness = 1
	sparks.direction = Vector3.UP
	sparks.spread = 85
	sparks.initial_velocity_min = 1.4
	sparks.initial_velocity_max = 4.8
	sparks.gravity = Vector3.DOWN * 12
	var mesh := BoxMesh.new()
	mesh.size = Vector3(.045,.1,.045)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = tint
	mesh.material = mat
	sparks.mesh = mesh
	add_child(sparks)
	sparks.emitting = true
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
