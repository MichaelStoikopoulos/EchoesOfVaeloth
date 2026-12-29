extends RefCounted

# Skeleton space (+Z forward). The palm frame's Y follows the haft from
# pommel to head, Z points from wrist to knuckles and X points to the left.
var haft := Basis.IDENTITY
var shield := Basis.IDENTITY
var center := Vector3.ZERO
var guard_hand := Vector3.ZERO
var torso := Basis.IDENTITY
var hips := Vector3.ZERO
var swing := 0.0
var combo := 0
var heavy := false
var block := 0.0
var spacing := 0.0

func sample(clock: float, blocking: bool, two_handed: bool, guard_weight := -1.0) -> void:
	heavy = two_handed
	swing = fposmod(clock,2.0)
	combo = int(floor(clock/2))%3
	var reverse := combo == 1
	var overhead := combo == 2 or heavy
	var sign_x := -1.0 if reverse else 1.0
	var wind := smoothstep(.10,.59,swing)
	var hit := smoothstep(.59,1.0,swing)
	var follow := smoothstep(1.0,1.29,swing)
	var recover := smoothstep(1.29,1.97,swing)
	var active := 0.0 if blocking else wind-recover
	block = smoothstep(.1,.66,swing)-smoothstep(1.23,1.91,swing) if blocking else 0.0
	if guard_weight >= 0:
		block = guard_weight
	var impact := 0.0 if blocking else hit-recover
	var yaw := sign_x*(-.35*active+.55*impact)
	if overhead:
		yaw *= .36
	torso = Basis(Vector3.UP,yaw-.24*block)*Basis(Vector3.RIGHT,.095*impact+.08*block)
	hips = Vector3(.038*yaw,-.035-.045*block-.045*impact,.026*impact)
	shield = Basis(Vector3.UP,.92+.24*active-.87*block)
	guard_hand = Vector3(.236,.91,.284)+Vector3(-.115,.115,.014)*block+Vector3(.126,-.035,-.155)*active
	var ready := Basis(Vector3.FORWARD,-.97 if heavy else -.10)*Basis(Vector3.RIGHT,.13)
	var home := Vector3(0,.94,.266) if heavy else Vector3(-.28,.97,.258)
	var wind_center := Vector3(-.32,.99,.14) if not reverse else Vector3(-.105,1.02,.244)
	var contact := Vector3(-.181,.922,.326)
	var finish := Vector3(-.11,.84,.285) if not reverse else Vector3(-.327,.85,.222)
	var prep := Basis(Vector3.UP,-1.23*sign_x)*Basis(Vector3.RIGHT,.96)
	var end := Basis(Vector3.UP,.64*sign_x)*Basis(Vector3.RIGHT,1.74)
	if overhead:
		wind_center = Vector3(-.078,1.168,.245) if heavy else Vector3(-.28,1.215,.13)
		contact = Vector3(-.065,.92,.258) if heavy else Vector3(-.198,.916,.313)
		finish = Vector3(-.054,.81,.239) if heavy else Vector3(-.245,.77,.245)
		prep = Basis(Vector3.BACK,.36 if heavy else .15)*Basis(Vector3.RIGHT,-.32)
		end = Basis(Vector3.RIGHT,2.13)
		if heavy and combo == 1:
			prep = Basis(Vector3.UP,.65)*Basis(Vector3.RIGHT,.54)
			wind_center = Vector3(-.065,1.04,.255)
			end = Basis(Vector3.UP,-.54)*Basis(Vector3.RIGHT,1.83)
		elif heavy and combo == 0:
			prep = Basis(Vector3.BACK,.81)*Basis(Vector3.RIGHT,.12)
			wind_center = Vector3(-.09,1.025,.25)
			end = Basis(Vector3.UP,.46)*Basis(Vector3.RIGHT,1.89)
	var strike := Basis(Vector3.RIGHT,PI/2)
	haft = ready.slerp(prep,wind).slerp(strike,hit).slerp(end,follow).slerp(ready,recover)
	center = home.lerp(wind_center,wind).lerp(contact,hit).lerp(finish,follow).lerp(home,recover)
	if blocking and heavy:
		center += Vector3(0,.085,.016)*block
		haft = haft.rotated(Vector3.BACK,.36*block)
	elif blocking:
		haft = ready.rotated(Vector3.BACK,.18*block)
		center = home+Vector3(-.048,-.072,-.106)*block
	spacing = (.161-.055*impact) if heavy else 0.0

func frame(left: bool) -> Basis:
	return shield if left and not heavy else haft

func offset(s: float) -> Vector3:
	var axes := frame(s>0)
	return axes.z*.075 - axes.x*(.040*s)

func wrist(s: float) -> Vector3:
	var grip := guard_hand if s>0 and not heavy else center-haft.y*spacing*s
	return grip-offset(s)

# The load trails the chest by a fraction of a step. Each footfall produces
# one dip, while the shoulders alternate once per full left/right cycle.
func carry(beat: float, weight: float, forward: float, run: float) -> void:
	var lag := beat - (.46 if heavy else .31)
	var sway := cos(lag)*weight
	var pump := -sin(lag)*weight*forward
	var dip := cos(2*lag)*weight*lerpf(.011,-.017,run)
	if heavy:
		# Move a single shaft so both hands keep the same spacing.
		center += Vector3(.033*sway+.022*pump,dip-.016*sway,.018*pump)
		haft = Basis(Vector3.UP,.115*pump)*Basis(Vector3.BACK,-.085*sway)*haft
	else:
		# The hammer swings opposite the shield, which stays closer to the ribs.
		center += Vector3(.025*sway,dip+.035*sway,.065*pump)
		guard_hand += Vector3(.021*sway,dip-.024*sway,-.047*pump)
		haft = Basis(Vector3.RIGHT,.105*pump)*Basis(Vector3.BACK,-.075*sway)*haft
		shield = Basis(Vector3.UP,.12*pump)*Basis(Vector3.BACK,-.08*sway)*shield
