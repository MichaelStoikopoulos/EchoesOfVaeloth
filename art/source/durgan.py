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

finish = sculpt

start('Hips', (0,59,0))
profile(0,0, [(41,29,20),(55,25,18),(67,22,17)], teal, 16)
profile(0,0, [(41,29.3,20.3),(43,29,20)], brass, 16)
profile(0,0, [(56,26,19),(65,25,19)], hide, 16)
box((0,60,-19),(14,9,3),gold)
box((0,60,-21),(10,6,2),iron)
for s in [-1,1]:
    box((s*16,60,-16),(6,10,5),leather)
    box((s*16,60,-19),(4,2,2),brass)
    drape([(s*5,56,-17,5),(s*6,42,-21,6),(s*8,28,-20,7)],teal,brass,2,1,.6)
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
drape([(0,104,19,21),(0,92,25,26),(0,68,27,25),(0,36,32,31)],teal,brass,5,0,1.3)
ring(0,77,30,13,2.4,brass,3)
for side in [-1,1]:
    # Outer shoulder strap and overlapped, flared tassets.
    strand([(side*19,105,-14),(side*22,93,-19),(side*17,78,-18)],
           [2.4,2.9,1.8],hide)
    for i in range(3):
        y = 63+i*5
        box((side*(18-i),y,-16),(15,6,6),iron,side*.26,1.5)
        box((side*(18-i),y-2,-19),(15,.9,1),brass,side*.26)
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
visage((0,120,-8),(1.44,1.36,1.27),skin,auburn,'55727b')
# Swept-back copper mane. The sides gather behind the jaw into bound plaits.
oval((0,126,-2),(12.8,13.4,13.2),auburn,n=24)
tints = [hair,fire,auburn,'824523','914927','693620','a96737']
for s in (-1,1):
    for j in range(38):
        x = s*(9+3.6*sin(pi*j/38))
        z = -12+j*.52
        lock([(x*.66,134,z),(x,131,z),(x*1.1,125,z+2),(s*14,119,z+2)],
             [.21,1.5,1.5,.1],rng.choice(tints))
    for j in range(83):
        x = rng.uniform(.0,12.85)
        y = 139-6.5*(x/13)**2+rng.random()*1.8
        lock([(s*x,128-x*.12,-18+x*.51),(s*x-1.6,y-6,-15+x*.44),
                (s*(x+.32)+1.4,y,-5),(s*x,y-3,6),(s*x*.85,120,13),(s*x*.62,102,17)],
               [.33,1.47,1.61,1.4,1.5,.04],rng.choice(tints),6)
    for j in range(44):
        z = rng.uniform(-12,6)
        lock([(s*9,132,z),(s*12,124,z),(s*13.8,113,z+1),(s*11,101,z-4)],
               [.14,1.66,1.05,.05],rng.choice(tints),6)
    # Layered beard with forked lower edge, two braids and engraved cuffs.
    for j in range(110):
        t = rng.random()
        z = rng.uniform(-28,-20)
        y = 72+t*13+rng.random()*6
        lock([(s*t*11,112+t*7,-19+t*7),(s*t*13,105,-22+t*3),
                (s*t*14+1.3*sin(16*t),99,z-1),(s*t*13-1.6*cos(14*t),88,z),(s*t*12+sin(t*12),y,z+3)],
               [.33,1.32,1.37,.96,.04],rng.choice(tints),5)
    for k in range(3):
        strand([(s*(10.3+1.47*cos(i*.88+k*tau/3)),106-i*1.25,-27+1.47*sin(i*.88+k*tau/3))
                for i in range(21)], [1.32]*21,tints[k],8)
    for y,paint in [(79,gold),(80,iron),(82,brass),(84,gold)]:
        profile(s*10.3,-27,[(y,3.2,3.2),(y+1.7,3.2,3.2)],paint)
    strand([(s*10.3,80,-27),(s*11.7,73,-25)],[2.6,.1],hair)
    for i in range(16):
        d = rng.uniform(-1.5,1.5)
        lock([(s,122+d*.5,-20.3),(s*5,122.8+d,-20.9),(s*11,123+d,-16)],
             [.21,.47,.02],rng.choice(tints))
    for i in range(24):
        d = rng.uniform(-1.3,1.6)
        strand([(s*.2,113+d,-21),(s*6,112+d,-23),(s*11,107+d,-25),
                (s*14,102+d,-23)],[.18,.74,.54,.04],rng.choice(tints),5)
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
strand([(x,y,-35),(x,y,-38)], [36,33],iron,40)
ring(x,y,-35.5,39,4,gold)
ring(x,y,-38.5,31,1,brass)
ring(x,y,-39,24,3,gold,3)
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
