extends Node3D

const S = preload("shapes.gd")
var arm := Node3D.new()
var boots: Array[Node3D] = []
var phase := 0.0

func build(foe: bool) -> void:
	var cloth := "83273b" if foe else "116570"
	var steel := "473747" if foe else "8697ac"
	var trim := "a6493b" if foe else "e5ad53"
	if foe:
		scale = Vector3(.92,1.25,.92)
	for sign_x in [-1,1]:
		boots.append(S.part(self,Vector3(sign_x*.17,.18,0),Vector3(.26,.36,.34),"332127"))
		S.part(self,Vector3(sign_x*.38,.86,0),Vector3(.33,.31,.49),steel,8)
		S.part(self,Vector3(sign_x*.38,.94,0),Vector3(.35,.07,.51),trim,8)
	S.part(self,Vector3(0,.61,0),Vector3(.78,.68,.59),cloth,8)
	S.part(self,Vector3(0,.52,0),Vector3(.81,.12,.62),"432823",8)
	S.part(self,Vector3(0,.52,-.32),Vector3(.16,.14,.05),trim)
	S.part(self,Vector3(0,1.09,0),Vector3(.54,.42,.49),"211921",8)
	for x in [-.1,.1]:
		S.part(self,Vector3(x,1.1,-.244),Vector3(.09,.048,.045),"ff3939" if foe else "ffebbc",0,true)
	if not foe:
		for x in [-.115,0,.115]:
			S.part(self,Vector3(x,.88,-.298),Vector3(.18,.5-absf(x),.22),"c56029",6)
	S.part(self,Vector3(0,1.29,0),Vector3(.62,.27,.57),steel,8)
	S.part(self,Vector3(0,1.21,0),Vector3(.66,.062,.61),trim,8)
	S.part(self,Vector3(0,1.36,0),Vector3(.08,.15,.57),trim)
	S.part(self,Vector3(0,.73,.279),Vector3(.58,.68,.08),cloth)
	add_child(arm)
	arm.position.y = .79
	S.part(arm,Vector3(.33,0,-.38),Vector3(.23,.24,.46),"533329")
	S.part(arm,Vector3(.33,0,-.78),Vector3(.09,.09,1.05),trim)
	S.part(arm,Vector3(.33,0,-1.23),Vector3(.54,.31,.29),steel)
	S.part(arm,Vector3(.33,0,-1.23),Vector3(.13,.35,.32),trim)

func animate(dt: float, speed: float, swing: float, hurt: bool) -> void:
	phase += speed*dt*3
	for i in 2:
		boots[i].position.z = sin(phase+i*PI)*minf(.15,speed*.06)
	arm.rotation.y = lerpf(-1.35,1.65,swing) if swing >= 0 else -.25
	rotation.y = arm.rotation.y*.21
	rotation.x = -.3 if hurt else 0.0
	position.y = absf(sin(phase)) * minf(.04,speed*.02)
