"""Rebuild the rigid-jointed GLB with Blender 4.3. See docs/ART-DIRECTION.md."""
import math
from math import sin, cos, pi, tau
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector, Euler, Color

bpy.ops.wm.read_factory_settings(use_empty=True)
# Artist coordinates: centimetres, +Y up, -Z forward. Author the bind pose in
# absolute coordinates, then move each segment to its anatomical pivot.
iron, steel, edge, gold, brass = '263248', '536980', 'a4b6c3', 'edb855', 'a46c31'
hide, leather, teal, seam = '301d22', '754432', '106270', '269391'
hair, fire, auburn = 'aa3c19', 'e1742b', '602117'
skin, cheek, shadow = 'd88960', 'f4ad76', '78362a'
metal = {iron, steel, edge, gold, brass}
objects = {}
pivots = {}
mats = []
for name, sheen, rough in [('Cloth and skin', 0, .74), ('Forged metal', .46, .38)]:
    mat = bpy.data.materials.new(name)
    mat.metallic, mat.roughness = sheen, rough
    mat.diffuse_color = (1, 1, 1, 1)
    mats.append(mat)


def axis(p):
    x, y, z = p
    return Vector((x, -z, y)) * .01


def start(name, pivot, parent=None):
    global part, points, faces, paints
    part = name
    points, faces, paints = [], [], []
    pivots[name] = axis(pivot)
    obj = bpy.data.objects.new(name, bpy.data.meshes.new(name))
    objects[name] = obj
    if parent:
        obj.parent = objects[parent]
    obj.location = pivots[name] - pivots.get(parent, Vector())
    bpy.context.collection.objects.link(obj)


def finish():
    mesh = objects[part].data
    mesh.from_pydata([axis(p) - pivots[part] for p in points], [], faces)
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    for mat in mats:
        mesh.materials.append(mat)
    layer = mesh.color_attributes.new(name="Patina", type="BYTE_COLOR", domain="CORNER")
    for poly, paint in zip(mesh.polygons, paints):
        poly.material_index = int(paint in metal)
        rgb = Color([v / 255 for v in bytes.fromhex(paint)]).from_srgb_to_scene_linear()
        for i in poly.loop_indices:
            layer.data[i].color = (*rgb, 1)


def loft(rows, paint):
    n = len(rows[0])
    offset = len(points)
    for row in rows:
        points.extend(row)
    shell = [tuple(range(offset, offset+n))]
    for j in range(len(rows)-1):
        for i in range(n):
            a = offset+j*n+i
            b = offset+j*n+(i+1) % n
            shell.append((a, b, b+n, a+n))
    shell.append(tuple(range(len(points)-n, len(points))))
    faces.extend(shell)
    paints.extend([paint]*len(shell))


def profile(x, z, rings, paint, n=12):
    loft([[(x+rx*sin(tau*i/n), y, z-rz*cos(tau*i/n)) for i in range(n)]
          for y, rx, rz in rings], paint)


def oval(center, size, paint, rotation=(0, 0, 0), n=10):
    rot = Euler(rotation).to_matrix()
    x, y, z = size
    rows = []
    for a in [-1.47, -1.02, -.5, 0, .5, 1.02, 1.47]:
        rows.append([Vector(center) + rot @ Vector((x*cos(a)*sin(i*tau/n),
                    y*sin(a), z*cos(a)*cos(i*tau/n))) for i in range(n)])
    loft(rows, paint)


def box(center, size, paint, rot=0, bevel=.7):
    x, y, z = (s/2 for s in size)
    b = min(bevel, x*.45, y*.45, z*.45)
    matrix = Euler((0, 0, rot)).to_matrix()
    rows = []
    for h, r in [(-y,b*.8), (-y+b,0), (y-b,0), (y,b*.8)]:
        a, c = x-r, z-r
        rows.append([Vector(center)+matrix @ Vector((u,h,v)) for u, v in
                    [(-a+b,c),(a-b,c),(a,c-b),(a,-c+b),(a-b,-c),(-a+b,-c),(-a,-c+b),(-a,c-b)]])
    loft(rows, paint)


def strand(path, radii, paint, n=7):
    rows = []
    path = list(map(Vector, path))
    side = (path[1]-path[0]).orthogonal().normalized()
    for i, (p, r) in enumerate(zip(path, radii)):
        tangent = (path[min(i+1,len(path)-1)]-path[max(0,i-1)]).normalized()
        normal = tangent.cross(side).normalized()
        side = normal.cross(tangent)
        rows.append([p+r*(side*cos(tau*j/n)+normal*sin(tau*j/n)) for j in range(n)])
    loft(rows, paint)


def ring(x, y, z, radius, width, paint, gaps=0):
    for k in range(gaps or 1):
        start_angle = tau*k/(gaps or 1) + .36
        span = tau/(gaps or 1) - (.23 if gaps else 0)
        rows = []
        steps = 40 if not gaps else 10
        for j in range(steps+1):
            a = start_angle + span*j/steps
            rows.append([(x+r*sin(a), y+r*cos(a), z+d)
                         for r,d in [(radius,-.45),(radius,.45),(radius-width,.45),(radius-width,-.45)]])
        loft(rows, paint)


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
# Short split back mantle, visible from the game camera.
for s in [-1,1]:
    box((s*10,74,22),(19,59,3),teal,s*-.045)
    box((s*19,74,24),(1.4,58,1),seam,s*-.045)
    box((s*10,46,24),(18,2,1.3),gold)
    box((s*14,94,24),(8,8,2),brass,pi/4)
ring(0,76,24.5,12,2.7,gold,3)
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
    box((x,111,0),(11,3,11),brass,pi/4)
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
ring(x,y,-39,14,3,brass)
oval((x,y,-39),(11,11,6),steel)
oval((x,y,-44),(5,5,2),gold)
finish()

out = Path(__file__).resolve().parents[1] / 'durgan.glb'
bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_vertex_color='ACTIVE',
                           export_animations=False, export_texcoords=False)
