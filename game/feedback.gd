extends Node

const CUES := {
	&"step": preload("../art/audio/step.wav"),
	&"swing": preload("../art/audio/swing.wav"),
	&"hit": preload("../art/audio/hit.wav"),
	&"heavy": preload("../art/audio/heavy.wav"),
	&"clash": preload("../art/audio/clash.wav"),
	&"bow": preload("../art/audio/bow.wav"),
	&"arrow": preload("../art/audio/arrow.wav"),
	&"cast": preload("../art/audio/cast.wav"),
	&"arcane": preload("../art/audio/arcane.wav")
}
@export_range(0, 1) var sound_level := .8
@export_range(0, 1) var vibration := .75
@export_range(0, .15, .005) var shake_metres := .055
const DURATION := .19
var shake_left := 0.0
var voices: Array[AudioStreamPlayer3D] = []
var random := RandomNumberGenerator.new()

func play(cue: StringName, point: Vector3, pitch := 1.0) -> void:
	if sound_level <= 0 or DisplayServer.get_name() == "headless":
		return
	var voice: AudioStreamPlayer3D
	for candidate in voices:
		if not candidate.playing:
			voice = candidate
			break
	if not voice:
		if voices.size() >= 16:
			return
		voice = AudioStreamPlayer3D.new()
		voice.unit_size = 20
		voice.max_distance = 60
		add_child(voice)
		voices.append(voice)
	voice.global_position = point
	voice.stream = CUES[cue]
	voice.pitch_scale = pitch * random.randf_range(.94, 1.06)
	voice.volume_db = linear_to_db(sound_level)
	voice.play()

func contact(kind: StringName, point: Vector3, source: Node) -> void:
	if kind in [&"blink",&"shadow"]:
		return
	var heavy := kind in [&"heavy", &"parry"]
	if heavy:
		shake_left = DURATION
	play(&"clash" if kind == &"parry" else kind, point, 1.24 if kind == &"parry" else 1.0)
	if source and vibration > 0:
		var pulse := Vector3(.26,.12,.065)
		if heavy:
			pulse = Vector3(.55,.95,.16)
		elif kind == &"clash":
			pulse = Vector3(.7,.38,.095)
		source.rumble(pulse.x*vibration, pulse.y*vibration, pulse.z)

# Apply only after sampling input. Never change the camera's aim or focus.
func shake(camera: Camera3D, dt: float) -> void:
	shake_left = maxf(0, shake_left - dt)
	var elapsed := DURATION - shake_left
	var amplitude := shake_metres * pow(shake_left / DURATION, 2)
	camera.h_offset = amplitude * sin(89 * elapsed)
	camera.v_offset = amplitude * cos(68 * elapsed) * .68
