extends "gait.gd"

# A cycle goes from one left-foot landing to the next. Support distance
# limits how far a boot travels under the hip while it's on the floor.
var frequency: float
var support: float
var heel_lift: float
var track: float
var compression: float
var sway: float
var pitch: float
var twist: float
var roll: float
var landed := false

func _init(hero: String) -> void:
	match hero:
		"Kael":
			frequency = 1.68
			support = .58
			heel_lift = .34
			track = .073
			compression = .058
			sway = .024
			pitch = .12
			twist = .22
			roll = .052
		"Elyndra":
			frequency = 1.52
			support = .48
			heel_lift = .215
			track = .061
			compression = .027
			sway = .014
			pitch = -.028
			twist = .115
			roll = .023
		"Nyssara":
			frequency = 1.97
			support = .61
			heel_lift = .285
			track = .09
			compression = .04
			sway = .017
			pitch = .26
			twist = .255
			roll = .074

func travel(velocity: float, dt: float) -> void:
	speed = velocity
	weight = move_toward(weight,clampf(speed/.9,0,1),dt*10)
	run = move_toward(run,smoothstep(1.35,3.8,speed),dt*7)
	cadence = lerpf(frequency*.62,frequency,run)
	stance = minf(lerpf(.58,.34,run),support*cadence/maxf(speed,.01))
	var next := cycle+cadence*dt*weight
	landed = speed > .15 and floori(next*2) != floori(cycle*2)
	cycle = fposmod(next,1.0)

func pelvis(clock: float) -> Vector3:
	var beat := TAU*(cycle-stance*.5)
	var breath := .004*sin(clock*2.35)
	# Compress over the planted foot and rise between contacts.
	var drop := lerpf(.018,compression,run)*(.5+.5*cos(2*beat))
	return Vector3(sway*cos(beat)*weight,lerpf(breath-.009,-drop,weight),0)

func recovery(side: float) -> float:
	return maxf(0,(foot_phase(side)-stance)/(1-stance))

func foot_pitch(side: float, forward: float) -> float:
	var u := recovery(side)
	return sin(TAU*u)*lerpf(.16,.535,run)*weight*forward*(1-u)

func placement(side: float, rest: Vector3, heading: Vector3) -> Vector3:
	var phase := foot_phase(side)
	var u := recovery(side)
	var distance := (.5*stance-minf(phase,stance))*speed/cadence
	# Swing past the standing leg with a bent knee and a trailing heel.
	var drive := sin(TAU*u)
	distance += speed/cadence*stance*smoothstep(0,1,u)
	distance -= drive*lerpf(.085,.18,run)*weight
	var lift := sin(PI*u)*lerpf(.085,heel_lift,run)*weight*(1+.32*drive)
	var lane := lerpf(.115,track,weight)+.047*absf(heading.x)*weight
	var path := heading*distance
	var x := side*maxf(.062,lane+side*path.x)
	return Vector3(x,rest.y+lift,rest.z+path.z+.06*side*(1-weight))
