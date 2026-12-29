"""Generate Kael and Elyndra with Blender 4.3 in background mode."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
from meshkit import *

pine, moss, leaf = '1c2a22', '445032', '787448'
ink, silk, ivory, pearl = '232339', '343452', 'd4c7af', 'ebe9df'
wood, braid, dark = '925029', '422619', '25191b'
frost = '74eaff'
import random
rng = random.Random(37)
finish = sculpt
gold, brass, leather = 'b89555', '87663c', '583c2e'
metal.update([gold,brass])


def face(elf):
    flesh = 'f1ccbb' if elf else 'b9805b'
    start('Head', (0, 153, -1), 'Torso')
    visage((0,165,-2),(.94 if elf else 1.07,1.03,1.04),flesh,
           '94715b' if elf else dark,'53849a' if elf else '443420',elf)
    locks = [pearl,'b7b2aa','e1d9cb','d7cbc2'] if elf else ['2c211c','4c3628','241c18','392820']
    oval((0,171,1.6),(8.88,7.75,9.94),locks[1],n=24)
    for s in [-1,1]:
        # Side part and temple locks cover the transition from crown to ear.
        for j in range(31):
            t = j/30
            z = -7.65+12*t
            x = s*(7.1+t*1.6)
            lock([(s*3.5,176,z*.66),(x,174,z),(x+s*1.1,170,z+.6),
                  (s*9.3,166.4,z+1.3),(s*9.2,163.4,z+2)],
                 [.34,1.14,1.13,.91,.08],rng.choice(locks))
        for i in range(66):
            t = rng.uniform(.0,1.0)
            x = s*(.4+7.82*t)
            h = 178-5*t*t+rng.uniform(-.28,.33)
            if elf:
                path = [(x*.8,h-7,-9+t*2),(x,h-1,-5),(x*1.12,h,1),
                        (x*.95,174,8),(x*.4,171,13)]
            else:
                path = [(x*.68,173,10),(x,h-1,4),(x-1.8,h+.82,-3),
                        (x+.63,h-3,-8),(x+1.3,169+3*cos(t*4),-10+t*2)]
            lock(path,[.17,.74,.83,.68,.056],rng.choice(locks),5)
        for i in range(29):
            z = rng.uniform(-5,5)
            x = s*rng.uniform(7.7,9.0)
            strand([(x*.8,174,z),(x,170,z-1),(x,166,z),
                    (x*.95,162 if elf else 154+rng.random()*5,z+4)],
                   [.46,.62,.56,.06],rng.choice(locks),5)
        if elf:
            for j in range(12):
                lock([(s*7,174,-6),(s*8.6,167,-7),(s*8,158,-8),(s*(9+j*.21),149+j*.33,-10)],
                     [.31,.36,.23,.02],rng.choice(locks))
            strand([(0,168,-11.8),(s*6,170,-9),(s*9,172,-3)],[.36,.51,.22],gold)
            ring(s*8.6,161,-2,1.46,.36,gold)
            strand([(s*8,171,-6),(s*8.7,166,-7),(s*8,158,-8),(s*10,151,-9)],
                   [.48,.73,.51,.02],pearl)
        else:
            for i in range(33):
                z = rng.uniform(-4,6)
                lock([(s*6,174,z),(s*10,167,z-1),(s*9,162,z+1),(s*12,154+rng.random()*5,z+4)],
                     [.32,.93,.87,.02],rng.choice(locks))
            for i in range(60):
                t = rng.random()
                strand([(s*8*t,159+5*t**3,-11+t*t*6),
                        (s*7*t,155+4*t*t,-11.2+t*t*5),
                        (s*6*t,152+4*t*t+1.8*rng.random(),-10.3+t*t*4)],
                       [.18,.61,.09],rng.choice(locks),5)
            strand([(0,160,-12),(s*2,160,-12),(s*4.3,157,-9)],[.18,.63,.1],braid)
    if elf:
        box((0,168,-12.1),(1.6,1.6,.7),frost,pi/4)
        profile(0,12,[(170,3,3),(174,4,4)],gold)
        for j in range(3):
            strand([(cos(i*.9+j*tau/3)*1.6,171-i*1.2,13+min(i,12)*.77+sin(i*.9+j*tau/3)*1.6)
                    for i in range(39)], [1.73-.017*i for i in range(39)],locks[j],8)
        profile(0,22,[(124,2.7,2.7),(128,2.8,2.8)],gold)
        strand([(0,125,22),(1,115,23)],[2.5,.1],pearl)
    finish()


def tailor(elf):
    cloth, lining = (ink, ivory) if elf else (pine, moss)
    start('Hips',(0,93,0))
    profile(0,0,[(77,18,14),(89,18,13),(101,14,11)],cloth)
    for s in (-1,1):
        drape([(s*8,94,12,9),(s*11,79,16,12),(s*13,64,21,14),
               (s*15,16 if elf else 45,27,15)],silk if elf else hide,brass,3)
        if elf:
            strand([(s*9,91,-12),(s*11,73,-15),(s*16,50,-22),(s*20,42,-14)],[4,4,3,.2],silk)
            strand([(s*9,91,-16),(s*11,73,-19),(s*16,50,-25),(s*20,42,-14)],[1,.85,.7,.1],gold)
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
        # Swept open collar, long ivory stole and fitted split gown.
        for s in [-1,1]:
            loft([[(s*x,y,z) for x,z in [(w*.25,-13),(w,-5),(w,7),(w*.24,11),
                     (w*.23,10),(w-1,6),(w-1,-5),(w*.25,-12)]]
                  for y,w in [(142,10),(151,14),(161,19)]],ivory)
            strand([(s*3,142,-13),(s*14,152,-6),(s*19,161,-5)],[.43,.68,.28],gold)
            drape([(s*5,99,-14,4),(s*7,82,-17,5),(s*11,62,-22,6),(s*19,23,-24,7)],
                  ivory,gold,2,1,.86)
            for i in range(6):
                strand([(s*9,141-i*5,-14),(0,136-i*5,-16)],[.38,.26],brass)
        box((0,142,-13),(7,7,3),gold,pi/4)
        box((0,142,-15),(4,4,2),frost,pi/4)
        box((0,121,15),(22,49,3),ivory)
        ring(0,119,17,8,2,gold,3)
        strand([(-14,91,16),(15,125,17)],[4,4],leather)
        for x,y in [(-14,91),(14,124)]:
            strand([(x,y,16),(x+2,y+2,16)],[5,5],gold)
    else:
        drape([(0,148,11,19),(0,128,19,25),(-2,91,23,26),(-5,51,28,30)],pine,leaf,5,1,5)
        for i in range(4):
            profile(0,1,[(134+i*4,28-i*3,18-i*1.4),(140+i*4,25-i*3,17-i*1.4)],
                    moss if i%2 else pine,24)
        for s in [-1,1]:
            drape([(s*12,147,-10,8),(s*15,136,-16,11),(s*22,120,-13,9)],moss,leaf,3,.6,3)
        strand([(-19,135,-14),(0,121,-15),(15,100,-8)],[2,3,2],hide)
        ring(13,141,-17,5,1.6,gold,3)
        # Diagonal quiver and individually fletched arrows.
        strand([(-15,94,23),(15,148,20)],[5.3,6.4],leather,16)
        for y in (0,1,8):
            strand([(15-y,148-y*1.8,20),(14-y,146-y*1.8,20)],[6.8,6.8],brass,16)
        for i in range(6):
            x = 14+rng.uniform(-3,4)
            h = rng.uniform(164,173)
            z = 20+rng.uniform(-4,4)
            strand([(x,145,z),(x+12,h,z)],[.38,.33],wood)
            strand([(x+8,h-8,z),(x+12,h,z)],[1.31,.68],leaf if i%2 else ivory,4)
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
        if elf:
            strand([(x,115,-5),(x+s*2,108,-10),(x+s*3,96,-12),(x+s*5,80,-8)],
                   [6.8,7.7,6,.22],ink)
            strand([(x+s*6,115,-5),(x+s*9,108,-10),(x+s*9,96,-12),(x+s*5,80,-8)],
                   [.6,.6,.54,.08],gold)
        hand = 'ebc4af' if elf else hide
        oval((x,112,-29),(5.2,5.7,5.3),hand)
        for j in range(4):
            oval((x+s*3.2,108.5+j*2.35,-31),(2.5,1.18,4.2),hand)
        oval((x-s*2.7,114,-33),(1.72,3.8,2),hand,(0,.2,s*.6))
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
