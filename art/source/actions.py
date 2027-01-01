"""Build the editable Blender actions and bake their controls for the Godot rigs.

Run from the checkout with blender -b --factory-startup --python-exit-code 1
--python art/source/actions.py. Add -- --export to rebake an edited blend file.
"""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Quaternion as Q, Vector as V

ROOT = Path.cwd()
BLEND = ROOT / 'art/source/HeroActions.blend'
AXES = Q((1, 0, 0), math.pi/2)
SETS = dict(Durgan=('Hammer','Axe'), Kael=('Bow','Greatsword'),
            Elyndra=('Staff','Sword'), Nyssara=('Dagger','Shortsword'))
BODIES = dict(Durgan='DurganV2', Kael='Human', Elyndra='Elf', Nyssara='DarkElf')
# One left-to-left cycle. Shoulder advance, elbow flexion, wrist flexion.
SWINGS = {
    'Free': [(24,100,4),(12,102,2),(-17,101,-3),(-45,94,-6),(-56,84,-4),(-44,79,0),(-14,82,3),(14,91,5)],
    'Bow': [(29,58,-1),(22,65,-3),(6,78,-1),(-12,88,-2),(-19,96,-6),(-12,88,-4),(6,74,0),(22,61,1)],
    'Staff': [(18,74,4),(15,77,2),(9,82,1),(2,86,-1),(-4,89,-3),(-2,89,-1),(6,82,4),(14,78,5)],
    'Grace': [(21,49,6),(12,53,7),(-7,55,7),(-27,51,5),(-34,41,1),(-23,35,-1),(-5,37,2),(14,42,4)],
    'Sword': [(23,65,11),(16,70,12),(2,78,10),(-14,88,7),(-21,95,5),(-12,88,6),(3,77,8),(18,68,10)],
    'Knife': [(27,79,16),(13,86,17),(-16,97,14),(-46,109,10),(-60,113,6),(-50,100,4),(-18,86,9),(14,79,14)],
    'Hammer': [(30,74,7),(21,77,7),(8,86,5),(-8,97,3),(-17,99,1),(-10,90,4),(6,81,8),(23,75,8)],
    'Shield': [(7,55,0),(3,56,0),(-8,57,0),(-20,58,0),(-26,59,0),(-21,58,0),(-9,57,0),(2,56,0)]
}
REST = dict(Free=(4,46,3), Bow=(12,62,2), Staff=(7,78,3), Grace=(1,35,6),
            Sword=(7,57,9), Knife=(13,64,16), Hammer=(11,81,6), Shield=(-12,54,1))
# Two-handed control keys: grip midpoint in metres, pitch, yaw, edge inclination.
READY = {'Axe':(-.032,.752,.333,6,0,61),'Greatsword':(-.025,1.215,.32,35,0,35)}
# Each combo has distinct anticipation, contact and follow-through poses.
CUTS = {
    'Axe': [
        ((-.16,1.025,.314,8,-32,45),(-.07,.89,.324,90,0,0),(.065,.566,.434,118,48,8)),
        ((.09,1.01,.34,32,36,-16),(-.07,.91,.33,90,0,0),(-.124,.594,.412,115,-53,8)),
        ((-.09,1.24,.297,-35,0,24),(-.07,.90,.32,90,0,0),(-.068,.571,.44,126,0,0))],
    'Greatsword': [
        ((-.21,1.4,.22,29,-67,28),(-.03,1.28,.45,90,0,0),(.19,1.09,.24,113,68,13)),
        ((.19,1.17,.23,58,66,-16),(0,1.29,.43,90,0,0),(-.22,1.41,.2,65,-66,15)),
        ((-.06,1.62,.21,-41,0,12),(-.03,1.19,.47,90,0,0),(-.07,.94,.29,131,0,0))]
}
# Single-hand anticipation, contact and exit. Upper arm elevation, forearm
# elevation, sweep, weapon pitch, weapon yaw. Negative yaw winds to the right.
STRIKES = {
    'Hammer': [(34,63,-72,5,-62),(18,28,45,13,57),(81,62,-18,-39,-9)],
    'Sword': [(14,43,-65,28,-80),(35,-4,41,61,58),(72,65,-25,-33,-18)],
    'Dagger': [(8,25,-35,31,-54),(8,25,35,31,54),(41,43,-20,15,-18)],
    'Shortsword': [(25,41,-62,21,-67),(25,41,62,21,67),(64,56,-23,-10,-15)]
}
Z = V((0,0,1))
X = V((1,0,0))
Y = V((0,1,0))

def rot(pitch=0,yaw=0,roll=0):
    return Q(Y,math.radians(yaw)) @ Q(X,math.radians(pitch)) @ Q(Z,math.radians(roll))

def mix(a,b,t):
    return tuple(x+(y-x)*t for x,y in zip(a,b))

def fk(s, angles, spread, yaw=0, roll=0):
    shoulder, elbow, wrist = angles
    a = rot(90-shoulder,yaw,s*spread)
    b = rot(90-shoulder-elbow,yaw)
    palm = b @ rot(wrist,0,roll)
    arm,fore = lengths[s]
    pos = shoulders[s]+a@Z*arm+b@Z*fore
    return pos,palm

def locomotion(weapon, i, amount):
    pair = {'Bow':('Free','Bow'),'Staff':('Staff','Grace'),'Sword':('Sword','Grace'),
            'Hammer':('Hammer','Shield')}.get(weapon,('Knife','Knife'))
    if weapon in READY:
        load = [1,.79,.07,-.66,-1,-.76,-.07,.66][i]*amount
        x,y,z,p,yaw,r = READY[weapon]
        return [(V((x+.036*load,y+.022*load,z+.035*load)),rot(p+11*load,13*load,r-6*load))]
    out = []
    for j,key in enumerate(pair):
        s = 2*j-1
        angles = mix(REST[key],SWINGS[key][(i+j*4)%8],amount)
        spread = {'Bow':24,'Grace':14,'Staff':27,'Knife':23,'Hammer':21,'Shield':32}.get(key,15)
        yaw = 15 if key=='Shield' else s*8 if key=='Knife' else -s*6 if key=='Free' else 0
        pos,palm = fk(s,angles,spread,yaw,s*9 if key=='Knife' else 0)
        if key=='Shield':
            palm=rot(4,86-5*amount,-8)
        out.append((pos,palm))
    return out

def attack(weapon, combo, stage):
    if weapon in CUTS:
        key = CUTS[weapon][combo][stage]
        return [(V(key[:3]),rot(*key[3:]))]
    if weapon=='Bow':
        return [[(V((-.08,1.43,.345)),rot(0,35)),(V((.042,1.42,.573)),rot(0,0,-6))],
                [(V((-.112,1.515,.075)),rot(-4,18)),(V((.025,1.445,.641)),rot(1,0,-7))],
                [(V((-.205,1.5,-.047)),rot(-7,19)),(V((.027,1.434,.63)),rot(5,0,-9))]][stage]
    if weapon=='Staff':
        return [[(V((-.30,1.19,.25)),rot(10,0,9)),(V((.145,1.31,.39)),rot(-12,-19))],
                [(V((-.343,1.37,.11)),rot(-36,-9,16)),(V((.08,1.25,.25)),rot(-32,-42))],
                [(V((-.14,1.27,.46)),rot(64,0,6)),(V((.12,1.31,.46)),rot(6,-15))]][stage]
    out = locomotion(weapon,0,0)
    twin = weapon in ('Dagger','Shortsword')
    for j in range(2):
        s=2*j-1
        if twin and combo!=2 and j!=combo:
            out[j]=fk(s,(-21,89,13),22,s*14)
            continue
        if not twin and j:
            out[j]=fk(s,(-17,82,0),30,15)
            if weapon=='Hammer':
                out[j]=(fk(s,(-16,62,0),35,6)[0],rot(4,81,-8))
            continue
        wind = STRIKES[weapon][combo]
        sign = -s if twin else (-1 if combo==1 else 1)
        if twin and j and combo==2:
            wind=(wind[0],wind[1],-wind[2],wind[3],-wind[4])
        forward = 80 if weapon=='Dagger' else 68
        hit = (forward,4,0,90,0)
        end = (41,-18,sign*(19 if twin else 39),117,sign*(35 if twin else 62))
        if combo==2:
            end=(38,-41,0,137,0)
        upper,lower,yaw,pitch,edge=[wind,hit,end][stage]
        wrist,_=fk(s,(upper,90-upper+lower,0),8,yaw)
        out[j]=(wrist,rot(pitch,edge))
    return out

def controls(weapon,pose,lean,yaw,drop):
    dual=weapon in READY
    arms=[]
    spine=rot(lean,yaw)
    hips=V((0,drop,0))
    mid,shaft=pose[0]
    distance={'Axe':.1425,'Greatsword':.0725}.get(weapon,0)
    for j in range(2):
        s=2*j-1
        wrist,axes=pose[0 if dual else j]
        shoulder=spine@(shoulders[s]-waist)+waist+hips
        if dual:
            wrist=mid-shaft@Y*(distance*s)-V((-.04*s,.025,.095))
        else:
            wrist=wrist+hips
        pole=V((.28*s,-1,-1.45)).normalized()
        if weapon=='Axe':
            pole=V((1.65*s,-1,-.82)).normalized()
        if weapon=='Bow' and not j and yaw<-25:
            pole=V((-1,.24,-.58)).normalized()
        a,b=lengths[s]
        path=wrist-shoulder
        length=max(abs(a-b)+.002,min(path.length,a+b-.002))
        direction=path.normalized()
        along=(length*length+a*a-b*b)/(2*length)
        elbow=direction*along+(pole-direction*pole.dot(direction)).normalized()*math.sqrt(max(0,a*a-along*along))
        forward=(direction*length-elbow).normalized()
        # Parallel transport the palm from the forearm. Allow a small
        # deflection toward the grip, never a folded wrist at full extension.
        neutral=Z.rotation_difference(forward)
        bend=forward.rotation_difference(axes@Z)
        limit=math.radians(13 if weapon in ('Bow','Staff') else 18)
        palm=Q().slerp(bend,min(1,limit/max(.001,bend.angle))) @ neutral
        if weapon=='Axe':
            # Roll the two fists around the haft, bringing the elbows out
            # as the blade travels forward. Keep both thumbs toward the head.
            drive=max(0,(shaft@Y).z)
            palm=shaft@rot(0,-s*(10+100*drive))@rot(-16)
        if weapon in ('Dagger','Shortsword'):
            palm=palm@rot(0,0,s*9)
        grip=wrist+palm@V((-.043*s,0,.108))
        if not dual and weapon not in ('Bow','Staff','Hammer') and abs(yaw)<1 and lean<13:
            axes=palm@rot(12 if weapon=='Sword' else 17)
        arms.append((grip,axes,pole,palm))
    if weapon=='Axe':
        # The shared haft supplies both grips. Use the spare OffGrip position
        # for the planted stance (lateral spread, knee turnout, fore/aft).
        arms[1]=(V((.097,.32,.053)),rot(0,20),*arms[1][2:])
    return [(hips,spine),(mid,shaft) if dual else arms[0][:2],arms[1][:2],
            arms[0][2:],arms[1][2:]]

NAMES=['Root','MainGrip','OffGrip','RightPalm','LeftPalm']
BOOTS=['WalkBoot','RunBoot']

def make_rig(name):
    data=bpy.data.armatures.new(name)
    rig=bpy.data.objects.new(name,data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active=rig
    bpy.ops.object.mode_set(mode='EDIT')
    for key in NAMES+BOOTS:
        bone=data.edit_bones.new(key)
        bone.head=(0,0,0)
        bone.tail=(0,.13,0)
    bpy.ops.object.mode_set(mode='OBJECT')
    rig.animation_data_create()
    return rig

def action(name,keys,loop=False):
    act=bpy.data.actions.new(name)
    act.use_fake_user=True
    act['cycle']=loop
    rig.animation_data.action=act
    previous={}
    for frame,values in keys:
        for label,(loc,q) in zip(BOOTS if name.endswith("Step") else NAMES,values):
            bone=rig.pose.bones[label]
            bone.location=AXES@loc
            orientation=AXES@q@AXES.inverted()
            if label in previous and previous[label].dot(orientation)<0:
                orientation.negate()
            previous[label]=orientation
            bone.rotation_quaternion=orientation
            for prop in ['location','rotation_quaternion']:
                bone.keyframe_insert(data_path=prop,frame=frame,group=label)
    for curve in act.fcurves:
        for point in curve.keyframe_points:
            point.handle_left_type=point.handle_right_type='AUTO_CLAMPED'
        if loop:
            curve.modifiers.new('CYCLES')

def key_axe_edge():
    # The supplied axe has its edge along local -X and the haft along +Y.
    # Measure travel at the steel head, including translation of both hands.
    grip=rig.pose.bones['MainGrip']
    roll=rig.pose.bones['OffGrip']
    samples={}
    for frame in range(17,44):
        bpy.context.scene.frame_set(frame)
        q=AXES.inverted()@grip.rotation_quaternion.normalized()@AXES
        samples[frame]=(AXES.inverted()@grip.location+q@Y*.65,q)
    previous=rot(0,20)
    for frame in range(18,43,2):
        before,after=samples[frame-1][0],samples[frame+1][0]
        travel=samples[frame][1].inverted()@(after-before)
        angle=math.atan2(travel.z,-travel.x)
        q=rot(0,math.degrees(angle))
        if previous.dot(q)<0:
            q.negate()
        previous=q
        roll.rotation_quaternion=AXES@q@AXES.inverted()
        roll.keyframe_insert(data_path='rotation_quaternion',frame=frame,group='OffGrip')
    # Hold the blade at the bottom, then return to the carry on the short arc.
    roll.keyframe_insert(data_path='rotation_quaternion',frame=46,group='OffGrip')
    q=rot(0,20)
    if previous.dot(q)<0:
        q.negate()
    roll.rotation_quaternion=AXES@q@AXES.inverted()
    roll.keyframe_insert(data_path='rotation_quaternion',frame=64,group='OffGrip')

def build(hero,weapon):
    idle_pitch={'Durgan':5,'Nyssara':11,'Kael':3,'Elyndra':0}[hero]
    drop={'Durgan':-.04,'Nyssara':-.065,'Kael':-.027,'Elyndra':-.016}[hero]
    if weapon=='Axe':
        idle_pitch,drop=11,-.085
    def rest(i=0,amount=0):
        return controls(weapon,locomotion(weapon,i,amount),idle_pitch,0,drop+(.046*amount if weapon=='Axe' else 0))
    if weapon==SETS[hero][0]:
        # Lift in cm and pitch during the unplanted part of one step.
        lift,pitch={
            'Durgan': ([0,5,14,19,17,12,8,4,0],[0,9,16,14,6,-3,-6,-5,0]),
            'Kael': ([0,15,32,37,32,23,14,8,0],[0,17,26,19,3,-7,-11,-7,0]),
            'Elyndra': ([0,9,18,23,21,17,12,6,0],[0,9,17,15,9,2,-3,-3,0]),
            'Nyssara': ([0,14,26,30,27,19,11,5,0],[0,14,24,17,5,-4,-7,-5,0])
        }[hero]
        drive=[0,-.7,-1,-.72,0,.68,1,.65,0]
        action(weapon+'Step',[(i*4,[
            (V((0,h*.01,d*.085)),rot(pitch[i]*.32)),
            (V((0,lift[i]*.01,d*(.12 if hero=='Durgan' else .18))),rot(pitch[i]))
        ]) for i,(h,d) in enumerate(zip([0,3,7,9,8,6,4,2,0],drive))])
    tuck=locomotion(weapon,0,0)
    tuck=[(V((v.x*.77,v.y+.053,v.z*.74)),r) for v,r in tuck]
    action(weapon+'Tuck',[(0,controls(weapon,tuck,idle_pitch+17,0,drop-.042))])
    low=[(v-Y*.12,rot(18)@r) for v,r in locomotion(weapon,0,0)]
    if weapon=='Hammer':
        # The relaxed arm is already low. Keep the fist within elbow reach.
        low[1]=locomotion(weapon,0,0)[1]
    action(weapon+'Swap',[(0,rest()),(12,controls(weapon,low,idle_pitch+4,0,drop)),(28,rest())])
    action(weapon+'Idle',[(0,rest())])
    for suffix,amount in [('Walk',.56),('Run',1)]:
        action(weapon+suffix,[(i*4,rest(i%8,amount)) for i in range(9)],True)
    if weapon in ('Axe','Hammer'):
        stance=[(V((0,.963,.385)),rot(12,0,71))] if weapon=='Axe' else [
            (V((-.326,.87,.105)),rot(13,0,7)),(V((.091,1.054,.302)),rot())]
        action(weapon+'Guard',[(0,controls(weapon,stance,9,-14,drop-.044))])
    if weapon in ('Bow','Staff'):
        bow=weapon=='Bow'
        aim=controls(weapon,attack(weapon,0,0),1,-41 if bow else -22,drop)
        full=controls(weapon,attack(weapon,0,1),2,-56 if bow else -39,drop-.016)
        release=controls(weapon,attack(weapon,0,2),4 if bow else 14,-53 if bow else 17,drop-.03)
        action(weapon+'Aim',[(0,aim)])
        keys=[(0,aim),(22,full),(30,full),(34,release),(41,release),(64,aim)] if bow else [
            (0,aim),(17,full),(23,full),(32,release),(39,release),(64,aim)]
        action(weapon+'1',keys)
        return
    for combo in range(3):
        sign=-1 if combo==1 else 1
        if combo==2:
            sign=.35
        if weapon=='Axe':
            # Load the rear leg, rotate through contact and settle low before
            # lifting the heavy head back to the ready position.
            wind=controls(weapon,attack(weapon,combo,0),4,-35*sign,-.078)
            hit=controls(weapon,attack(weapon,combo,1),19,15*sign,-.117)
            end=controls(weapon,attack(weapon,combo,2),31,33*sign,-.17)
            wind[0][0].x=-.068*sign
            hit[0][0].x=.044*sign
            end[0][0].x=.102*sign
            action(weapon+str(combo+1),[(0,rest()),(18,wind),(32,hit),(42,end),(46,end),(64,rest())])
            key_axe_edge()
            continue
        wind=controls(weapon,attack(weapon,combo,0),idle_pitch-6,-30*sign,drop-.018)
        hit=controls(weapon,attack(weapon,combo,1),idle_pitch+9,13*sign,drop-.046)
        end=controls(weapon,attack(weapon,combo,2),idle_pitch+14,26*sign,drop-.06)
        action(weapon+str(combo+1),[(0,rest()),(18 if combo==2 else 15,wind),(32,hit),
               (43 if combo==2 else 41,end),(64,rest())])

def vector(v):
    return '('+', '.join('%.7g'%x for x in v)+')'

def export(hero):
    lines=['[gd_resource type="AnimationLibrary" format=3]']
    entries=[]
    for act in sorted(bpy.data.actions,key=lambda a:a.name):
        if not act.name.startswith(SETS[hero]):
            continue
        rig.animation_data.action=act
        lines.extend(['','[sub_resource type="Animation" id="'+act.name+'"]',
                      'resource_name = "'+act.name+'"','loop_mode = '+str(int(act['cycle']))])
        labels=BOOTS if act.name.endswith("Step") else NAMES
        tracks=[[] for _ in range(2*len(labels))]
        frames=int(act.frame_range[1])
        for frame in range(0,frames+1,2):
            bpy.context.scene.frame_set(frame)
            for i,label in enumerate(labels):
                pose=rig.pose.bones[label].matrix
                loc=AXES.inverted()@pose.translation
                q=AXES.inverted()@pose.to_quaternion()@AXES
                tracks[2*i].append('Vector3'+vector(loc))
                tracks[2*i+1].append('Quaternion'+vector((q.x,q.y,q.z,q.w)))
        for i,values in enumerate(tracks):
            prefix='tracks/%d/'%i
            if len(set(values))==1:
                values=values[:1]
            times=', '.join(str(j/max(1,len(values)-1)) for j in range(len(values)))
            lines.extend([prefix+'type = "value"',prefix+'path = NodePath(".:'+labels[i//2]+('Rotation' if i%2 else 'Position')+'")',
                          prefix+'interp = 1',prefix+'loop_wrap = false',prefix+'keys = {',
                          '"times": PackedFloat32Array('+times+'),',
                          '"transitions": PackedFloat32Array('+', '.join(['1']*len(values))+'),',
                          '"update": 0,','"values": ['+', '.join(values)+']','}'])
        entries.append('&"'+act.name+'": SubResource("'+act.name+'")')
    lines+=['','[resource]','_data = {',',\n'.join(entries),'}']
    (ROOT/'art/motion'/(hero+'.tres')).write_text('\n'.join(lines)+'\n')

editing='--export' in sys.argv
if editing:
    bpy.ops.wm.open_mainfile(filepath=str(BLEND))
else:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
for hero,asset in BODIES.items():
    if not editing:
        bpy.ops.import_scene.gltf(filepath=str(ROOT/'art/preview/characters'/(asset+'_Base_2K.glb')))
        model=next(o for o in bpy.data.objects if o.type=='ARMATURE' and o.name not in SETS)
        def joint(name):
            return AXES.inverted()@model.data.bones['mixamorig:'+name].head_local
        waist=joint('Spine')
        shoulders={}
        lengths={}
        for side,s in [('Left',1),('Right',-1)]:
            shoulders[s]=joint(side+'Arm')
            lengths[s]=((joint(side+'ForeArm')-shoulders[s]).length,
                        (joint(side+'Hand')-joint(side+'ForeArm')).length)
        for obj in list(bpy.data.objects):
            if obj.name not in SETS:
                bpy.data.objects.remove(obj,do_unlink=True)
        rig=make_rig(hero)
        for weapon in SETS[hero]:
            build(hero,weapon)
    else:
        rig=bpy.data.objects[hero]
    export(hero)
    rig.animation_data.action=bpy.data.actions[SETS[hero][0]+'Run']
if not editing:
    bpy.ops.outliner.orphans_purge(do_recursive=True)
    bpy.context.scene.frame_end=64
    bpy.ops.wm.save_as_mainfile(filepath=str(BLEND),compress=True)
