"""Generate Kael and Elyndra with Blender 4.3 in background mode."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from meshkit import *

pine, moss, leaf = '244034', '547039', '99ad52'
ink, silk, ivory, pearl = '262340', '493e78', 'f7eaca', 'dfddea'
wood, braid, dark = '925029', '422619', '25191b'
frost = '74eaff'


def face(elf):
    flesh = 'ffd6bd' if elf else 'c08156'
    locks = pearl if elf else braid
    start('Head', (0, 153, -1), 'Torso')
    profile(0, -2, [(155, 5, 6), (160, 9, 9), (168, 10, 10), (174, 9, 9)], flesh, 16)
    oval((0, 170, 1), (11, 11, 11), locks, n=16)
    for s in (-1, 1):
        oval((s*9.5, 163, -1), (2, 3.3, 2), flesh)
        if elf:
            strand([(s*9,162,-1),(s*12,165,0),(s*16,170,3)], [2,1.8,.1], flesh)
            ring(s*10, 159, -2, 1.65, .6, gold)
        oval((s*4,165,-11), (2.65,1.15,.75), dark, (0,0,s*.12))
        oval((s*4,164.8,-11.5), (2.1,.78,.45), ivory)
        oval((s*4,165,-11.9), (.89,.95,.38), teal if elf else pine)
        strand([(s*1.6,167,-12),(s*5,168,-11),(s*9,168,-8)], [.42,.85,.23], '86584b' if elf else dark)
        strand([(s*7,174,-8),(s*10,168,-6),(s*10,157 if elf else 162,-5)], [2,1.5,.1], locks)
        for j in range(3):
            strand([(s*(1+j*2),177-j,-8),(s*(6+j*2),176-j,-3),
                    (s*(7+j),172-j,6),(s*4,166,10)], [1,2.4,2.4,.4], ivory if elf else dark)
    strand([(0,166,-10),(0,162,-13),(0,161,-12)], [1,1.55,1], flesh)
    oval((0,159,-10.35), (2.5,.65,.6), 'a0454a' if elf else shadow)
    if elf:
        strand([(-9,171,-7),(0,169,-12),(9,171,-7)], [.45,.65,.45], gold)
        box((0,169,-12.5),(2,2,.75),frost,pi/4)
        oval((0,177,9),(6,6,6),ivory)
        profile(0,11,[(171,4,4),(175,5,5)],gold)
        for j in range(11):
            oval(((-1)**j*.88,171-3.3*j,12+min(j,6)*1.3),
                 (3.4-j*.13,3.8,3), pearl if j%2 else ivory, (0,0,(-1)**j*.62))
        profile(0,20,[(134,2.5,2.5),(137,2.5,2.5)],gold)
        strand([(0,134,20),(0,127,21)],[2.5,.3],pearl)
    else:
        for i in range(-4,5):
            x = i*2.35
            strand([(x,177-abs(i),4),(x-2,179-abs(i),-3),(x+1,174-abs(i)*.45,-9),(x+3,169+2*cos(i),-11)],
                   [1.7,3.2,2.7,.3], wood if i in [-2,3] else braid)
            strand([(x,172,5),(x,166,9),(x+2,154+cos(i),10)],[3,3,.4],dark)
        for s in [-1,1]:
            strand([(s*9,165,-5),(s*8,158,-7),(s*4,155,-9),(0,154,-9)],[1.5,2,2.2,2],braid)
            strand([(0,161,-11),(s*4,160,-10),(s*6,158,-9)],[.6,1,.4],braid)
    finish()


def tailor(elf):
    cloth, lining = (ink, ivory) if elf else (pine, moss)
    start('Hips',(0,93,0))
    profile(0,0,[(77,18,14),(89,18,13),(101,14,11)],cloth)
    for s in (-1,1):
        # Split coat flares away from the boot path.
        bottom = 32 if elf else 64
        loft([[(s*x,y,z) for x,z in [(1,d-1),(w,d-2),(w+3,2),(w+5,3),(w+1,d),(1,d+1)]]
              for y,w,d in [(bottom,24,24),(69,20,18),(96,15,12)]], silk if elf else leather)
        strand([(s*23,bottom,24),(s*19,69,18),(s*15,96,12)],[.7,1,.8],gold)
        if elf:
            strand([(s*9,91,-12),(s*11,73,-15),(s*16,50,-14),(s*20,42,-14)],[4,4,3,.2],silk)
            strand([(s*9,91,-16),(s*11,73,-19),(s*16,50,-17),(s*20,42,-14)],[1,.85,.7,.1],gold)
        box((s*13,91,-10),(8,11,6),leather)
        box((s*13,92,-13),(3,3,1),brass,pi/4)
    finish()
    start('Torso',(0,93,0),'Hips')
    profile(0,0,[(93,16,12),(107,15,11),(131,22,15),(143,24,12),(149,11,8)],
            ink if elf else leather,16)
    profile(0,0,[(144,8,7),(161,6,6)], 'ffd6bd' if elf else 'c08156')
    for s in [-1,1]:
        strand([(s*18,142,-6),(s*9,129,-14),(s*5,99,-11)],[3,2.2,1.4],lining if elf else hide)
        for y in [113,120,127]:
            box((s*4,y,-14),(5,1.3,1.6),brass)
    for y in [95,101]:
        profile(0,0,[(y,17,13),(y+5,17,13)],hide)
        box((0,y+2,-13),(8,4,2),gold)
    if elf:
        profile(0,1,[(143,14,10),(151,18,12),(157,21,14)], ivory)
        profile(0,1,[(156,21,14),(157,21.5,14.5)],gold)
        box((0,142,-13),(7,7,3),gold,pi/4)
        box((0,142,-15),(4,4,2),frost,pi/4)
        box((0,121,15),(22,49,3),ivory)
        ring(0,119,17,8,2,gold,3)
        strand([(-14,91,16),(15,125,17)],[4,4],leather)
        for x,y in [(-14,91),(14,124)]:
            strand([(x,y,16),(x+2,y+2,16)],[5,5],gold)
    else:
        profile(0,0,[(134,29,18),(146,25,16),(152,13,12)],moss)
        profile(0,0,[(134,29.3,18.3),(136,29,18)],leaf)
        oval((0,144,13),(16,11,10),pine)
        strand([(-19,135,-14),(0,121,-15),(15,100,-8)],[2,3,2],hide)
        for i in range(-3,4):
            h = 63 + i*5 + (i%2)*6
            strand([(i*6,142,12),(i*7,127,16),(i*8,h+9,23),(i*8-4,h,24)],
                   [5,6,5,.3], moss if i%2 else pine)
        ring(0,118,23,10,2,gold,3)
        ring(13,141,-15,5,1.6,gold,3)
    finish()


def limbs(elf):
    for s, side in [(-1,'Right'),(1,'Left')]:
        x = s*10
        start(side+'Thigh',(x,89,0),'Hips')
        profile(x,0,[(48,7,7),(76,9,10),(87,8,9)], ink if elf else '49332d')
        finish()
        start(side+'Shin',(x,49,-1),side+'Thigh')
        profile(x,0,[(9,6,6),(36,8,9),(50,7,8)], hide)
        for y in [15,32,40]:
            profile(x,0,[(y,8.5,9),(y+3,8.5,9)], brass if elf else leather)
        box((x,47,-8),(10,11,3),steel if elf else leather,pi/4)
        finish()
        start(side+'Boot',(x,10,0),side+'Shin')
        box((x,3,-4),(14,5,25),dark)
        box((x,8,-4),(14,10,24),hide,bevel=3)
        box((x,9,-12),(14,7,8),steel if elf else leather,bevel=2)
        finish()
        x = s*23
        start(side+'Arm',(x,141,0),'Torso')
        profile(x,0,[(112,6,6),(137,8.5,9),(145,5,6)],silk if elf else pine)
        profile(x,0,[(131,10,10),(141,11,11),(147,6,6)],ivory if elf else leather)
        for y in [131,136]:
            profile(x,0,[(y,11,11),(y+1.6,11,11)],gold if elf else brass)
        finish()
        start(side+'Forearm',(x,112,0),side+'Arm')
        oval((x,112,0),(6,6,6),hide)
        strand([(x,112,0),(x,112,-25)], [7,5], ink if elf else leather)
        for z in [-6,-19,-23]:
            strand([(x,112,z),(x,112,z-2)],[7,7],gold if elf else brass)
        box((x,112,-29),(10,12,10),'ffd6bd' if elf else hide,bevel=3)
        finish()


def staff():
    start('Staff',(-23,112,-29),'RightForearm')
    profile(-23,-29,[(10,1.8,1.8),(156,2.2,2.2)],hide)
    for y in [10,72,100,122,147,153]:
        profile(-23,-29,[(y,2.7,2.7),(y+4,2.7,2.7)],gold)
    ring(-23,172,-29,18,2.4,gold,3)
    ring(-23,172,-29,13,1.2,brass,3)
    profile(-23,-29,[(157,.5,.5),(172,6,6),(176,5,5),(184,.2,.2)],frost,6)
    finish()


def bow():
    start('Bow',(23,112,-29),'LeftForearm')
    for s in [-1,1]:
        strand([(23,112,-29),(23,112+s*24,-33),(23,112+s*50,-27),
                (23,112+s*68,-15),(23,112+s*75,-17)],[2,2.7,2,1.2,.35],wood)
        for d in [9,20,45,65]:
            z = -29 if d==9 else (-32 if d==20 else (-28 if d==45 else -17))
            strand([(23,112+s*d,z),(23,112+s*(d+3),z)],[2.9,2.9],brass)
    finish()


for name in ['kael','elyndra']:
    elf = name == 'elyndra'
    tailor(elf)
    face(elf)
    limbs(elf)
    if elf:
        staff()
    else:
        bow()
    bpy.ops.export_scene.gltf(filepath=str(Path(__file__).resolve().parents[1]/(name+'.glb')),
                              export_format='GLB', export_vertex_color='ACTIVE',
                              export_animations=False, export_texcoords=False)
    for obj in objects.values():
        bpy.data.objects.remove(obj, do_unlink=True)
    objects.clear()
