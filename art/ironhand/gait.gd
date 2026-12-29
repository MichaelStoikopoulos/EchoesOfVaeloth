extends RefCounted

# Reference metres per second and full left-to-left cycles per second.
const WALK_SPEED := .88
const RUN_SPEED := 2.30
var speed := 0.0
var cycle := 0.0
var weight := 0.0
var run := 0.0
var stance := .56
var cadence := 1.25

func configure(value: float) -> void:
	speed = value
	weight = clampf(speed/WALK_SPEED,0,1)
	run = smoothstep(WALK_SPEED,RUN_SPEED,speed)
	stance = lerpf(.56,.36,run)
	cadence = lerpf(1.25,1.9,run)

func advance(target: float, dt: float) -> void:
	configure(move_toward(speed,target,5.6*dt))
	cycle = fposmod(cycle+cadence*dt,1.0)

func foot_phase(side: float) -> float:
	return fposmod(cycle + (.5 if side < 0 else 0.0),1.0)

# During support, counter the model's world displacement exactly.
# The shorter run stance leaves both feet airborne twice per cycle.
func ankle(side: float) -> Vector3:
	var t := foot_phase(side)
	var travel := speed/cadence
	var z := (.5*stance-t)*travel
	var lift := 0.0
	if t > stance:
		var u := (t-stance)/(1-stance)
		z += travel*smoothstep(0,1,u)
		lift = sin(PI*u)*lerpf(.085,.18,run)*weight
	return Vector3(-side*.039*weight,lift,z+.03*weight)

func pelvis(clock: float) -> Vector3:
	var beat := TAU*(cycle-stance*.5)
	var breath := .005*sin(clock*2.35)
	var drop := lerpf(.032-.013*cos(2*beat),.078+.018*cos(2*beat),run)
	return Vector3(.018*cos(beat)*weight,lerpf(breath-.009,-drop,weight),0)

func swing() -> float:
	return weight*cos(TAU*(cycle+.25-stance*.5))


# Keep the support distance within leg reach above the reference run speed.
func travel(velocity: float, dt: float) -> void:
	configure(minf(velocity,RUN_SPEED))
	if velocity > RUN_SPEED:
		var support_distance := stance*RUN_SPEED/cadence
		cadence += (velocity-RUN_SPEED)*.34
		stance = support_distance*cadence/velocity
	speed = velocity
	cycle = fposmod(cycle+cadence*dt,1.0)
