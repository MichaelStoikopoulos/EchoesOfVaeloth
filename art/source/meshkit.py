"""Shared centimetre-scale modelling primitives for Blender 4.3 character builds."""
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


def sculpt():
    """Smooth continuous surfaces but split the normals at hard forged edges."""
    finish()
    mesh = objects[part].data
    mesh.set_sharp_from_angle(angle=math.radians(47))
    for poly in mesh.polygons:
        poly.use_smooth = True


def drape(rows, paint, piping, folds=6, phase=0, hem=2):
    """A double-sided folded fabric panel. Rows give center, height, depth and half span."""
    panels = []
    for i, (x, y, z, width) in enumerate(rows):
        line = []
        for j in range(41):
            u = j/20-1
            f = u*pi*folds + phase + i*.27
            edge_y = hem*(sin(f*.76)+.5*sin(f*1.7)) if i == len(rows)-1 else 0
            line.append((x+u*width, y+edge_y, z+1.6*cos(f)+.38*sin(2*f)-u*u*width*.24))
        panels.append(line)
    loft([line+[(x,y,z-.62) for x,y,z in line[::-1]] for line in panels], paint)
    for index in (0,-1):
        strand([row[index] for row in panels], [.55]*len(panels),piping,5)
    strand(panels[-1], [.55]*41,piping,5)


def visage(origin, scale, skin_tint, brow, iris, elf=False):
    """Contoured jaw, eye sockets, cheekbones and nose. The eye line is local Y zero."""
    def pt(x,y,z):
        return tuple(v+k*h for v,k,h in zip(origin,scale,(x,y,z)))

    def arc(path, widths, tint):
        strand([pt(*p) for p in path],[w*scale[0] for w in widths],tint,8)

    def form(p, size, tint):
        oval(pt(*p),tuple(a*b for a,b in zip(size,scale)),tint,n=14)

    # Horizontal sections run from the chin through the brow and cranial vault.
    sections = [(-10.8,2.1,2.8,-5.7),(-10,4.2,5.9,-3),(-8,6.1,7.85,-.55),
                (-5,7.1,8.8,.22),(-2.2,8.2,9.3,.49),(-.5,8,9,.78),
                (1,8.1,9.2,.62),(2.5,8.2,9.55,.44),(6,8.3,9.4,.85),
                (8.5,7.6,8.2,1.22),(10.5,5.4,6.4,1.4),(11.6,1.2,2,1.3)]
    rings = []
    for y, rx, rz, cz in sections:
        row = []
        for i in range(48):
            a = tau*i/48
            x = rx*sin(a)
            z = cz-rz*cos(a)
            if cos(a)>0:
                z -= .98*math.exp(-((abs(x)-4.5)/2.6)**2 - ((y+2.1)/2.1)**2)
                z -= .76*math.exp(-((abs(x)-3.4)/2.7)**2 - ((y-1.6)/1.4)**2)
                z -= .74*math.exp(-(x/3.5)**2-((y+6)/2.3)**2)
            row.append(pt(x,y,z))
        rings.append(row)
    loft(rings,skin_tint)
    for s in (-1,1):
        form((s*7.9,-1,.3),(1.2,2.6,1.6),skin_tint)
        if elf:
            arc([(s*7.6,-1,.2),(s*10,1,1),(s*14,5,4)],[1.55,1.35,.04],skin_tint)
            arc([(s*8.7,-.5,-.4),(s*10,1,.1),(s*13,4,3.2)],[.19,.46,.02],'ba8371')
        form((s*3.35,.02,-7.88),(1.74,.66,.59),'ccb79f')
        form((s*3.17,.03,-8.4),(.56,.59,.22),iris)
        form((s*3.17,.03,-8.6),(.26,.39,.09),'160f13')
        form((s*3.02,.27,-8.68),(.113,.113,.06),'f3e7d6')
        arc([(s*1.5,-.05,-8.43),(s*3,.54,-8.5),(s*4.4,.45,-8.13),
             (s*5.45,.32,-7.12)],[.07,.15,.19,.02],'422725')
        arc([(s*1.5,-.13,-8.45),(s*3,-.54,-8.5),(s*4.7,-.27,-7.88)],
            [.05,.18,.04],skin_tint)
        arc([(s*1.36,1.4,-9.6),(s*3.3,2.05,-9.41),(s*5.2,2.36,-7.96),
             (s*6.66,1.92,-6.06)], [.18,.27 if elf else .52,.35,.04],brow)
        form((s*.88,-3.63,-9.6),(.74,.49,.79),skin_tint)
        form((s*.83,-3.96,-10.07),(.38,.17,.28),'693b32')
        arc([(0,-5.92,-9.61),(s*.58,-5.73,-9.62),(s*2.35,-6.1,-8.74)],
            [.23,.32,.045],'9c5750' if elf else '864e40')
    arc([(0,2,-8.7),(0,-.8,-9.14),(0,-3.31,-10.54),(0,-4,-9.79)],
        [.69,.67,.91,.5],skin_tint)
    form((0,-6.38,-9.36),(1.76,.35,.44),'b57067' if elf else 'a36a59')


def lock(path, widths, paint, n=5):
    """Catmull-Rom interpolation along a tapered hair lock."""
    pts = [Vector((*p,r)) for p,r in zip(path,widths)]
    result = []
    for i in range(len(pts)-1):
        a,b,c,d = pts[max(0,i-1)],pts[i],pts[i+1],pts[min(len(pts)-1,i+2)]
        for t in (0,.333,.667):
            result.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3))
    result.append(pts[-1])
    strand([p.xyz for p in result],[max(.018,p.w) for p in result],paint,n)
