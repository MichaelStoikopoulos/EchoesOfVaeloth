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
