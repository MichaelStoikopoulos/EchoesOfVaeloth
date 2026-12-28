"""Rebuild Durgan with Blender 4.3. See docs/ART-DIRECTION.md."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from meshkit import *
import random

rng = random.Random(827)
hair, auburn, fire = '783519', '46221b', 'ae5730'
skin, cheek = 'c48b68', 'd09775'
steel, iron, gold, brass = '596874', '303840', 'c5985e', '815734'
metal.update([steel, iron, gold, brass])
teal = '164049'
fur = ['584636','715b43','987d61','3a302b']

# Smooth round forged plates and organic forms, keeping sharp plate breaks.
def finish():
    import meshkit
    meshkit.finish()
    obj = objects[meshkit.part]
    obj.data.set_sharp_from_angle(angle=math.radians(47))
    for poly in obj.data.polygons:
        poly.use_smooth = True


start('Hips', (0,59,0))
profile(0,0, [(41,29,20),(55,25,18),(67,22,17)], teal, 16)
profile(0,0, [(41,29.3,20.3),(43,29,20)], brass, 16)
profile(0,0, [(56,26,19),(65,25,19)], hide, 16)
box((0,60,-19),(14,9,3),gold)
box((0,60,-21),(10,6,2),iron)
for s in [-1,1]:
    box((s*16,60,-16),(6,10,5),leather)
    box((s*16,60,-19),(4,2,2),brass)
    for y in [49,54]:
        box((s*23,y,0),(9,6,26),steel)
finish()

start('Torso', (0,64,0), 'Hips')
profile(0,0, [(63,23,17),(80,29,20),(96,35,20),(103,23,15)],iron)
for i in range(3):
    y = 65+i*6
    profile(0,0, [(y,25+i*2,19+i),(y+5,27+i*2,20+i)],steel)
    profile(0,0, [(y,25.5+i*2,19.5+i),(y+1,26+i*2,20+i)],brass)
profile(0,0, [(79,29,22),(93,36,23),(101,32,20),(107,21,17)],steel,16)
profile(0,0, [(101,33,21),(103,30,20)],edge,16)
profile(0,0, [(104,25,19),(109,23,17)],gold)
# Folded wool panels sweep out over the back of the belt.
for side in [-1, 1]:
    for j in range(10):
        x = (j+.5)*side
        z = 22+1.6*cos(j*1.72)
        bottom = 40+abs(j-5)*1.4
        strand([(x*1.7,102,z-6),(x*2,93,z),(x*2.15,71,z+2),
                (x*2.4,bottom+1,z+4)], [2,2.1,2.1,1.8], teal if j!=9 else brass)
    strand([(side*3,84,27),(side*13,75,27),(side*3,65,28)], [.95,1.3,.95],gold)
    # Pelt ruff, individual tapered tufts laid over a darker lining.
    for j in range(58):
        a = rng.uniform(-1.32,1.52)
        x, z = side*(24+5*cos(a)), 20*sin(a)
        y = 104+rng.uniform(-2,4)
        strand([(x*.67,y,z*.71),(x*.88,y+2,z),(x,y-rng.uniform(3,10),z*1.21)],
               [3.1,2.25,.12],rng.choice(fur),5)
    for j in range(16):
        t = j/15
        strand([(side*t*23,108,14),(side*t*25,106,21),(side*t*26,95+rng.random()*6,25)],
               [3.2,2.4,.15],rng.choice(fur),5)
finish()

start('Head',(0,105,-4),'Torso')
oval((0,119,-6),(16.5,17,15.5),skin,n=16)
oval((0,124,-1),(17.4,15,15.4),auburn,n=16)
for s in [-1,1]:
    oval((s*16,116,-6),(3.1,5,3.8),skin)
    oval((s*9,115,-17),(6,4,4),skin)
    oval((s*7,119,-20),(5.4,2.6,1.6),shadow)
    oval((s*7,119,-21.5),(3.4,1.3,.8),'ffdfac')
    oval((s*6.6,119,-22.3),(1.3,1.4,.6),'202029')
    strand([(s*1,121,-22),(s*7,123,-22),(s*15,123,-16)], [1.7,2.4,.5],auburn)
    strand([(s*12,129,-15),(s*15,121,-12),(s*16,108,-13)], [2,3.6,.6],hair)
    # Swept temple locks
    for j in range(3):
        strand([(s*14,125+j*2,-12),(s*16,127+j*2,1),(s*12,116+j*3,12)],
               [1.6,2.8,.4], [hair,fire,hair][j])
oval((0,116,-22),(5.1,5,5),cheek)
for j in range(-3,4):
    x = j*4
    h = abs(j)*1.3
    strand([(x,128-h,-16),(x-2,134-h,-11),(x,136-h,1),(x+2,130-h,12),(x*.55,111,16)],
           [2,4,4,3.6,.6],fire if j in [-2,1] else hair)
# Tied hair and engraved beard clasps
strand([(0,126,12),(0,116,18),(0,104,19),(0,95,21)], [7,6,4,1],hair)
profile(0,19,[(106,5,5),(110,5,5)],gold)
oval((0,105,-15),(16,12,10),auburn)
for s in [-1,1]:
    for j in range(3):
        strand([(s*(14-j*3),114,-16),(s*(14-j*3),104,-20-j*2),(s*7,88,-26)],
               [2.4,4.2,1],hair if j!=1 else fire)
    for j in range(6):
        oval((s*6,101-j*3.35,-26),(4.5-j*.24,4.6,3.7),hair if j%2 else fire,(0,0,(-1)**j*.67))
    profile(s*6,-26,[(79,3.8,3.6),(84,4.2,4)],gold)
    strand([(s*6,79,-26),(s*6,74,-26)],[3.3,.3],auburn)
    strand([(s*.5,111,-25),(s*8,111,-26),(s*16,105,-23),(s*18,108,-22)],
           [2,3.5,1.9,.25],fire)
# Flyaway locks, silver threads and overlapping moustache hairs.
for side in [-1,1]:
    for j in range(58):
        x = rng.uniform(1,14)
        z = -26+rng.uniform(-2,1.7)
        shade = rng.choice([auburn,hair,fire,'9a4623','653523','a79078' if j%10==0 else hair])
        strand([(side*x,112,-23),(side*(x+.9),104,z),(side*(x*.64+2),94,z-2),
                (side*(5+rng.random()*3),rng.uniform(82,90),z-.3)],
               [.33,.68,.44,.03], shade,5)
    for j in range(20):
        d = rng.uniform(-2,2)
        strand([(side,111+d,-26),(side*8,111+d,-29),(side*15,106+d,-26),
                (side*18,105+d,-24)],[.25,.6,.35,.04],rng.choice([hair,fire,auburn]),5)
    for j in range(36):
        x = rng.uniform(.3,14)
        y = 139-x*.44
        strand([(side*x,y-10,-15),(side*x,y-3,-11),(side*x,y,.1),
                (side*x*.8,y-7,13),(side*x*.33,116,18)],
               [.29,.75,.91,.68,.05],rng.choice([hair,fire,'8d4526']),5)
    oval((side*2.45,113.6,-25.5),(1.15,.68,.65),shadow)
    oval((side*7.1,119.7,-22.88),(.27,.29,.12),'f3eee1')
finish()

for s, side in [(-1,'Right'),(1,'Left')]:
    x = s*15
    start(side+'Thigh', (x,54,0),'Hips')
    profile(x,0, [(29,10,10),(50,12,13),(56,10,11)],hide)
    finish()
    start(side+'Shin',(x,31,-1),side+'Thigh')
    profile(x,0, [(9,9,10),(27,11,12),(34,10,11)],leather)
    profile(x,0, [(14,9.5,11),(27,12,13)],iron)
    for y in (16,25):
        profile(x,0, [(y,12,13),(y+2,12,13)],brass)
    box((x,30,-11),(15,15,7),steel,pi/4,2)
    box((x,30,-15),(6,6,2),gold,pi/4)
    finish()
    start(side+'Boot',(x,10,0),side+'Shin')
    box((x,3,-4),(22,6,33),hide,bevel=3)
    box((x,9,-4),(21,10,31),leather,bevel=4)
    box((x,9,-14),(22,10,14),steel,bevel=3)
    box((x,12,-10),(21,6,3),brass)
    finish()

    x = s*36
    start(side+'Arm',(x,96,0),'Torso')
    profile(x,0,[(70,9,10),(94,12,13)],hide)
    for i in range(3):
        y = 81+i*7
        r = 13+i*2
        profile(x,0, [(y,r,16+i),(y+7,r+1,17+i),(y+14,r*.6,10)],steel if i!=1 else iron)
        profile(x,0, [(y,r+.5,16.5+i),(y+1.6,r+.8,17+i)],gold)
    profile(x,0,[(102,18,19),(107,15,16),(111,9,9),(112,5,5)],steel)
    profile(x,0,[(102,18.3,19.4),(104,17.4,18.6)],edge)
    for a in range(0,360,45):
        oval((x+17.6*sin(math.radians(a)),98,18.9*cos(math.radians(a))),(1.4,1.5,1.4),gold,n=6)
    # Inlaid bosses and ridges on the pauldron.
    for a in range(0,360,30):
        u,v = sin(math.radians(a)),cos(math.radians(a))
        strand([(x+5*u,112,5*v),(x+14*u,108,15*v),(x+17*u,104,19*v)],
               [.63,.86,.51],brass)
    profile(x,0,[(111,7,7),(113,6,6),(114,3,3)],gold,16)
    for y in (85,92):
        for j in range(10):
            a = tau*j/10
            oval((x+(15+(y-85)*.26)*sin(a),y,18*cos(a)),(.84,.9,.84),brass,n=6)
    finish()
    start(side+'Forearm',(x,73,0),side+'Arm')
    oval((x,73,0),(10,10,10),iron)
    strand([(x,73,0),(x,73,-22)], [10,7.5],steel,10)
    for z in (-6,-18):
        strand([(x,73,z),(x,73,z-2)], [10,10],gold,10)
    box((x,73,-25),(15,16,14),leather,bevel=3)
    for j in range(4):
        box((x+s*6,67+j*4,-26),(5,3.8,12),iron)
    oval((x-s*4,78,-29),(4,5,5),hide)
    finish()

start('Hammer',(-36,73,-25),'RightForearm')
x, y = -36,73
strand([(x,y,-6),(x,y,-121)], [2.4,2.7],hide,10)
for z in [-6,-14,-36,-54,-67,-80,-92,-116]:
    strand([(x,y,z),(x,y,z-3)],[3.3,3.3],gold if z!=-116 else iron,10)
for z in range(-39,-90,-4):
    strand([(x,y,z),(x,y,z-2)],[2.65,2.65],leather)
box((x,y,-107),(39,19,23),steel,bevel=3)
for s in [-1,1]:
    box((x+s*17,y,-107),(4,21,25),brass)
    box((x+s*21,y,-107),(6,23,27),edge,bevel=2)
    box((x+s*24,y,-107),(1,15,19),iron)
box((x,y,-107),(12,22,25),iron)
for s in [-1,1]:
    box((x,y+s*11,-107),(8,1.4,8),gold,pi/4)
finish()

start('Shield',(36,73,-25),'LeftForearm')
x, y = 36,73
strand([(x,y,-29),(x,y,-35)], [39,38],iron,40)
strand([(x,y,-35),(x,y,-38)], [36,33],teal,40)
ring(x,y,-35.5,39,4,gold)
ring(x,y,-38.5,31,1,brass)
ring(x,y,-39,24,5,gold,3)
for i in range(16):
    a = tau*i/16
    oval((x+37*cos(a),y+37*sin(a),-36),(1.2,1.2,1.2),iron,n=6)
for i in range(4):
    a = i*pi/2
    box((x+28*cos(a),y+28*sin(a),-39),(5,5,2),edge,a+pi/4)
for j in range(24):
    a = tau*j/24
    for radius in (18,27):
        box((x+radius*cos(a),y+radius*sin(a),-39),(2.3,2.3,1),brass,a+pi/4)
ring(x,y,-39,14,3,brass)
oval((x,y,-39),(11,11,6),steel)
oval((x,y,-44),(5,5,2),gold)
finish()

out = Path(__file__).resolve().parents[1] / 'durgan.glb'
bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_vertex_color='ACTIVE',
                           export_animations=False, export_texcoords=False)
