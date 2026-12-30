extends "combat_pose.gd"

# Blender control actions are sampled at the simulation phase. The existing
# two-bone solver retargets these controls to each imported skeleton.
const SETS := {
	"Durgan":["Hammer","Axe"], "Kael":["Bow","Greatsword"],
	"Elyndra":["Staff","Sword"], "Nyssara":["Dagger","Shortsword"]
}
var library: AnimationLibrary
var hero: String
var axe_stance := Vector3.ZERO
var axe_roll := Basis.IDENTITY
var equip_left := 0.0
var aiming := 0.0
var draw := 0.0
var grip_distance := 0.0
var two_hands := false
var dodge := 0.0
var left_attack := false
var palms := [Basis.IDENTITY,Basis.IDENTITY]
var poles := [Vector3.DOWN,Vector3.DOWN]
var controls: Array[Transform3D] = []

func bind(id: String) -> void:
	hero = id
	library = load("res://art/motion/"+id+".tres")
	controls.resize(5)

func mix_clip(key: String, phase: float, weight: float) -> void:
	if weight <= 0:
		return
	var clip := library.get_animation(key)
	for i in controls.size():
		var origin: Vector3 = clip.value_track_interpolate(i*2,phase)
		var orientation: Quaternion = clip.value_track_interpolate(i*2+1,phase)
		var value := Transform3D(Basis(orientation.normalized()),origin)
		controls[i] = value if weight >= 1 else controls[i].interpolate_with(value,weight)

func playback(secondary: bool, attack: float, chain: int, guard: float, phase: float, motion: float, run: float) -> void:
	heavy = secondary
	two_hands = secondary and grip_distance > 0
	spacing = grip_distance*.5 if two_hands else 0
	swing = maxf(0,attack)
	combo = maxi(0,chain-1) if attack >= 0 else 0
	left_attack = hero == "Nyssara" and combo == 1
	draw = smoothstep(0,.82,swing)-smoothstep(1,1.94,swing)
	block = guard
	var key: String = SETS[hero][int(secondary)]
	mix_clip(key+"Walk",phase,1)
	mix_clip(key+"Run",phase,run)
	mix_clip(key+"Idle",0,1-motion)
	if key in ["Bow","Staff"]:
		mix_clip(key+"Aim",0,aiming)
	if attack >= 0:
		var blend := smoothstep(0,.36,swing)-smoothstep(1.55,2,swing)
		mix_clip(key+str(combo+1),swing*.5,blend)
	if hero == "Durgan":
		mix_clip(key+"Guard",0,guard)
	if equip_left > 0:
		var t := 1.0-equip_left/.22
		mix_clip(key+"Swap",t,smoothstep(0,.3,t)-smoothstep(.65,1,t))
	mix_clip(key+"Tuck",0,dodge)
	hips = controls[0].origin
	torso = controls[0].basis
	center = controls[1].origin
	haft = controls[1].basis
	if key == "Axe":
		# The shared midpoint already positions both hands. The otherwise
		# unused OffGrip control carries the stance and blade roll.
		axe_stance = controls[2].origin
		axe_roll = controls[2].basis
	else:
		guard_hand = controls[2].origin
		shield = controls[2].basis
	for i in 2:
		palms[i] = controls[i+3].basis
		poles[i] = controls[i+3].origin.normalized()

func frame(left: bool) -> Basis:
	return palms[int(left)]

func offset(s: float) -> Vector3:
	return frame(s>0)*Vector3(-.043*s,0,.108)

func wrist(s: float) -> Vector3:
	var grip := guard_hand if s>0 and not two_hands else center-haft.y*spacing*s
	return grip-offset(s)
