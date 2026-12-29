"""The drowned watch. Centimetre coordinates and local pivots match Figure."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from meshkit import *

rust, copper, plate, crimson = '673e32','aa673b','343c45','671e20'
metal.update([rust,copper,plate])
start('Watcher',(0,0,0))
profile(0,0,[(81,22,14),(106,17,13),(136,26,17),(151,18,13)],hide,24)
for y in [85,95,105,115]:
    profile(0,0,[(y,21,16),(y+9,23,17),(y+12,21,15)],plate,20)
    profile(0,0,[(y,22,17),(y+1.3,22,17)],rust,20)
profile(0,0,[(124,22,17),(139,28,18),(150,22,14),(155,11,10)],plate,24)
profile(0,0,[(93,23,17),(100,23,17)],hide,24)
box((0,96,-18),(13,8,2),copper,0,1)
drape([(0,149,18,26),(0,120,20,25),(0,80,24,28),(0,41,33,34)],crimson,rust,6,0,8)
for s in (-1,1):
    drape([(s*8,94,-16,8),(s*9,80,-19,8),(s*15,53,-16,9)],crimson,rust,2,1,4)
    for j in range(3):
        x = s*(29-j)
        y = 127+j*7
        profile(x,0,[(y,12,16),(y+7,13,17),(y+15,6,10)],plate,16)
        profile(x,0,[(y,12.5,16.5),(y+1.6,13,17)],copper,16)
    strand([(s*22,147,-9),(s*11,134,-18),(0,129,-18)],[1.6,1.3,.73],copper)
    strand([(s*28,143,3),(s*35,160,1),(s*40,170,-2)],[6,4,.02],rust)
ring(0,130,-19,7,1.6,copper,3)
box((0,130,-20),(5,5,2),'ff380e',pi/4)
# Conical closed helm and ragged, trailing crest.
profile(0,-3,[(147,8,9),(155,12,13),(172,13,14),(180,9,10),(187,1,1)],plate,24)
for y in [153,157,169]:
    profile(0,-3,[(y,13,14),(y+1.5,13,14)],rust,24)
for s in (-1,1):
    strand([(s*.6,163,-17),(s*6,165,-16),(s*11,167,-12)],[.88,1.36,.41],'ff380e')
    strand([(s*1,166,-18),(s*6,168,-17),(s*12,169,-11)],[1.1,1.45,.8],copper)
    strand([(s*9,158,-13),(s*14,173,-9),(s*20,195,3)],[2.6,3,.04],steel)
    for i in range(3):
        strand([(s*(3+2*i),160,-17+i),(s*(3+2*i),151,-15+i)],[.5,.25],hide)
strand([(0,150,-16),(0,165,-18),(0,178,-14),(0,186,-4)],[1,1.8,1.4,.7],copper)
for i in range(7):
    strand([(0,183,-3),(i-3,190,8),(i-3,186,19),(i-3,155+2*i,32)],
           [1.7,2.4,2,.1],crimson)
strand([(-29,133,0),(-34,105,0),(-25,88,-19)],[9,7,6],hide)
oval((-25,87,-19),(7,8,7),plate)
sculpt()
for s,name in [(-1,'Left'),(1,'Right')]:
    x = s*13
    start(name,(x,85,0),'Watcher')
    profile(x,0,[(12,7,8),(36,9,11),(54,8,9),(76,11,12),(90,10,9)],hide)
    profile(x,0,[(10,8,9),(37,10,12),(46,8,9)],plate)
    for y in (16,36):
        profile(x,0,[(y,10,12),(y+2,10,12)],rust)
    box((x,46,-9),(13,14,5),plate,pi/4)
    box((x,7,-4),(18,14,28),plate,bevel=4)
    box((x,3,-4),(19,5,29),hide)
    sculpt()
start('Maul',(0,107,0),'Watcher')
strand([(29,139,0),(33,110,-6),(33,107,-39)],[9,9,7],plate,12)
for z in [-9,-29]:
    strand([(33,107,z),(33,107,z-4)],[9,9],copper)
box((33,107,-41),(15,15,16),hide,bevel=3)
strand([(33,107,-15),(33,107,-135)],[2.75,2.75],hide,12)
for z in [-19,-51,-82,-108]:
    strand([(33,107,z),(33,107,z-4)],[3.3,3.3],copper)
box((33,107,-123),(40,22,25),plate,bevel=3)
for s in (-1,1):
    box((33+s*18,107,-123),(5,26,28),copper)
    box((33+s*22,107,-123),(6,25,27),steel)
    box((33,107+s*11,-123),(10,2,10),rust,pi/4)
sculpt()
bpy.ops.export_scene.gltf(filepath=str(Path(__file__).resolve().parents[1]/'sentinel.glb'),
                          export_format='GLB', export_vertex_color='ACTIVE',
                          export_animations=False, export_texcoords=False)
