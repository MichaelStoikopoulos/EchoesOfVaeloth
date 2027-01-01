"""Build the goblin's Blender actions and bake local bone tracks for Godot 4."""
import json
from math import cos, sin, tau, radians, sqrt
from pathlib import Path
import bpy
from mathutils import Quaternion as Q, Vector as V

ROOT = Path.cwd()
SOURCE = ROOT/'art/preview/mobs/Goblin_Base.glb'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(SOURCE))
rig = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
rig.animation_data_create()
bpy.context.scene.render.fps = 30
axis = Q((1,0,0), radians(90))
bones = {b.name.split(':')[-1]: b for b in rig.pose.bones}
rest = {name: axis.inverted() @ b.bone.head_local for name,b in bones.items()}

# Blender reorients the imported bones. Preserve the source GLB's rest
# rotations when transferring the baked motion to Godot's skeleton.
with SOURCE.open('rb') as f:
    f.seek(12)
    size = int.from_bytes(f.read(4),'little')
    f.read(4)
    nodes = json.loads(f.read(size))['nodes']
local = {}
for node in nodes:
    x,y,z,w = node.get('rotation',(0,0,0,1))
    local[node['name'].split(':')[-1]] = Q((w,x,y,z))

def rest_rotation(bone):
    if not bone:
        return Q()
    return rest_rotation(bone.parent) @ local[bone.name.split(':')[-1]]

world = {name: rest_rotation(b) for name,b in bones.items()}

def turn(pitch=0, yaw=0, roll=0):
    return Q((0,1,0),radians(yaw)) @ Q((1,0,0),radians(pitch)) @ Q((0,0,1),radians(roll))

def aim(a,b,delta):
    return (rest[b]-rest[a]).rotation_difference(V(delta))

def pose(frame, breath=0, glance=0, stride=None, coil=0, swipe=0, flinch=0, fall=0):
    # All targets use the unscaled model's +Z forward coordinates.
    run = stride is not None
    t = tau*(stride or 0)
    sway = sin(t)
    drop = .054+.006*breath+.031*coil+.016*swipe
    if run:
        drop += .009*cos(2*t)
    root = V((.016*sway,-drop,-.024+.044*swipe))
    body = turn(-93*fall,0,24*fall)
    yaw = 13*sway-32*coil+32*swipe+12*flinch
    lean = 28+5*breath+12*run+19*swipe-30*flinch
    rotations = {'Hips':turn(3,-9*sway,5*sway),
                 'Spine':turn(lean*.53,yaw*.45,-3*sway),
                 'Spine1':turn(lean*.82,yaw*.78,-6*sway),
                 'Spine2':turn(lean,yaw,-9*sway-11*flinch),
                 'Neck':turn(12+4*breath,glance*.4,glance*.14),
                 'Head':turn(-5+5*breath-26*flinch+8*swipe,glance,glance*.31-6*sway)}
    for side,s in [('Left',1),('Right',-1)]:
        # Plant one foot while the other folds up behind the bent knee.
        upper,shin,foot = [side+n for n in ('UpLeg','Leg','Foot')]
        hip = rest[upper]+root
        ankle = rest[foot]+V((s*.024,0,s*.044))
        lift = 0
        if run:
            phase = (stride + (.5 if s<0 else 0))%1
            lift = max(0,-sin(tau*phase))
            ankle.z = -.025+.132*cos(tau*phase)
            ankle.y += .083*lift
        a,b = (rest[upper]-rest[shin]).length,(rest[shin]-rest[foot]).length
        direction = (ankle-hip).normalized()
        d = min(a+b-.0001,(ankle-hip).length)
        along = (a*a-b*b+d*d)/(2*d)
        pole = V((s*.53,0,1))
        knee = direction*along+(pole-direction*pole.dot(direction)).normalized()*sqrt(max(0,a*a-along*along))
        rotations[upper] = aim(upper,shin,knee)
        rotations[shin] = aim(shin,foot,direction*d-knee)
        rotations[foot] = turn(24*lift,s*13)
        arm,elbow,hand = [side+n for n in ('Arm','ForeArm','Hand')]
        # A loose asymmetric claw carry, opposite the advancing leg.
        pump = -s*cos(t) if run else 0
        high = .18 if s>0 else -.08
        u = V((s*.56,-.88+high+.09*breath,-.24+.85*pump))
        v = V((s*.16,-.51+high+.65*pump+.12*breath,.91))
        if s<0:
            u = u.lerp(V((-.96,.54,-.58)),coil).lerp(V((.12,.42,1)),swipe)
            v = v.lerp(V((-.43,1,.41)),coil).lerp(V((.27,.65,1)),swipe)
        else:
            u = u.lerp(V((.45,-.46,.86)),coil).lerp(V((.74,-.61,-.81)),swipe)
        rotations[arm] = aim(arm,elbow,u)
        rotations[elbow] = aim(elbow,hand,v)
        rotations[hand] = turn(17-22*coil,0,s*9) @ rotations[elbow]
        for finger in ['Index','Middle','Ring','Pinky']:
            for j in range(1,4):
                rotations[hand+finger+str(j)] = rotations[hand] @ turn(0,0,-s*j*(22-9*swipe))
    for name,q in rotations.items():
        bone = bones[name]
        parent = bone.parent
        while parent and parent.name.split(':')[-1] not in rotations:
            parent = parent.parent
        prev = rotations[parent.name.split(':')[-1]] if parent else body.inverted()
        basis = axis.inverted() @ bone.bone.matrix_local.to_quaternion()
        bone.rotation_quaternion = basis.inverted() @ prev.inverted() @ q @ basis
        bone.keyframe_insert('rotation_quaternion', frame=frame)
    hips = bones['Hips']
    root.y -= .241*fall
    root.z -= .1*fall
    hips.location = hips.bone.matrix_local.to_quaternion().inverted() @ (axis @ root)
    hips.keyframe_insert('location',frame=frame)

def action(name):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    rig.animation_data.action = act

action('Idle')
for f,h,g in [(0,0,0),(13,1,0),(22,-.3,25),(29,-1,23),(33,-.5,-18),(45,.8,-19),(57,-.8,0),(66,0,0)]:
    pose(f,h,g)
action('Scurry')
for i in range(17):
    pose(i,stride=i/16)
action('Swipe')
pose(0)
pose(7,coil=.9)
pose(11,coil=1)
pose(15,swipe=1)
pose(18,swipe=.88)
pose(24,breath=.9)
pose(30)
action('Flinch')
pose(0)
pose(3,flinch=1)
pose(9)
action('Fall')
pose(0,flinch=.4)
pose(6,flinch=1,fall=.23)
pose(15,fall=1)
pose(18,fall=.94)
pose(23,fall=1)

def numbers(values):
    return ', '.join(format(v,'.7g') for v in values)

lines = ['[gd_resource type="AnimationLibrary" format=3]']
entries = []
for act in bpy.data.actions:
    rig.animation_data.action = act
    end = int(act.frame_range[1])
    lines.extend(['','[sub_resource type="Animation" id="'+act.name+'"]',
                  'resource_name = "'+act.name+'"','length = '+str(end/30),
                  'loop_mode = '+str(int(act.name in ('Idle','Scurry')))])
    tracks = {}
    for frame in range(end+1):
        bpy.context.scene.frame_set(frame)
        for name,bone in bones.items():
            basis = axis.inverted() @ bone.bone.matrix_local.to_quaternion()
            delta = basis @ bone.rotation_quaternion @ basis.inverted()
            q = (local[name] @ world[name].inverted() @ delta @ world[name]).normalized()
            key = (name,'rotation_3d')
            tracks.setdefault(key,[]).extend([frame/30,1,q.x,q.y,q.z,q.w])
        pos = axis.inverted() @ bones['Hips'].matrix.translation
        tracks.setdefault(('Hips','position_3d'),[]).extend([frame/30,1,*pos])
    for i,((name,kind),values) in enumerate(tracks.items()):
        prefix = 'tracks/%d/'%i
        lines.extend([prefix+'type = "'+kind+'"',prefix+'path = NodePath("Armature/Skeleton3D:mixamorig_'+name+'")',
                      prefix+'keys = PackedFloat32Array('+numbers(values)+')'])
    entries.append('&"'+act.name+'": SubResource("'+act.name+'")')
lines += ['','[resource]','_data = {',',\n'.join(entries),'}']
(ROOT/'art/motion/Goblin.tres').write_text('\n'.join(lines)+'\n')
