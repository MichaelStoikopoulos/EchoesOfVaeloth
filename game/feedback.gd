extends Node

const CUES := {
	&"step_left": [
		preload("../art/audio/stone_L1.wav"),
		preload("../art/audio/stone_L2.wav"),
		preload("../art/audio/stone_L3.wav")
	],
	&"step_right": [
		preload("../art/audio/stone_R1.wav"),
		preload("../art/audio/stone_R2.wav"),
		preload("../art/audio/stone_R3.wav")
	],
	&"swing": [
		preload("../art/audio/swing.wav"),
		preload("../art/audio/swing_2.wav"),
		preload("../art/audio/swing_3.wav")
	],
	&"hit": [
		preload("../art/audio/hit.wav"),
		preload("../art/audio/hit_2.wav"),
		preload("../art/audio/hit_3.wav")
	],
	&"heavy": [
		preload("../art/audio/heavy.wav"),
		preload("../art/audio/heavy_2.wav"),
		preload("../art/audio/heavy_3.wav")
	],
	&"clash": [
		preload("../art/audio/clash.wav"),
		preload("../art/audio/clash_2.wav"),
		preload("../art/audio/clash_3.wav")
	],
	&"bow": [
		preload("../art/audio/bow.wav"),
		preload("../art/audio/bow_2.wav"),
		preload("../art/audio/bow_3.wav")
	],
	&"arrow": [
		preload("../art/audio/arrow.wav"),
		preload("../art/audio/arrow_2.wav"),
		preload("../art/audio/arrow_3.wav")
	],
	&"cast": [
		preload("../art/audio/cast.wav"),
		preload("../art/audio/cast_2.wav"),
		preload("../art/audio/cast_3.wav")
	],
	&"arcane": [
		preload("../art/audio/arcane.wav"),
		preload("../art/audio/arcane_2.wav"),
		preload("../art/audio/arcane_3.wav")
	]
}
@export_range(0, 1) var sound_level := .8
@export_range(0, 1) var footstep_level := .35
@export_range(0, 1) var vibration := .75
@export_range(0, .15, .005) var shake_metres := .055
const DURATION := .19
var shake_left := 0.0
var voices: Array[AudioStreamPlayer3D] = []
var random := RandomNumberGenerator.new()
var last_take: Dictionary[StringName, int] = {}

func next_take(cue: StringName) -> AudioStream:
	var takes: Array = CUES[cue]
	var previous: int = last_take.get(cue, -1)
	var index := random.randi_range(0, takes.size()-1 if previous < 0 else takes.size()-2)
	if previous >= 0 and index >= previous:
		index += 1
	last_take[cue] = index
	return takes[index]

func play(cue: StringName, point: Vector3, pitch := 1.0) -> void:
	var step := cue in [&"step_left", &"step_right"]
	var level := sound_level * footstep_level if step else sound_level
	if level <= 0 or DisplayServer.get_name() == "headless":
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
	voice.stream = next_take(cue)
	if step:
		voice.pitch_scale = 1.0
	else:
		voice.pitch_scale = lerpf(1.0, pitch, .55) * random.randf_range(.983, 1.017)
	voice.volume_db = linear_to_db(level)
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
