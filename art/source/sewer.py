"""Run in Blender 4.3 from the repository root. See art/sewer/README.md."""
from pathlib import Path
from math import sin, cos, tau, sqrt
import sys
import bpy
import bmesh
from mathutils import Matrix

ROOT = Path.cwd()
SOURCE = ROOT/'art/preview/environment/sewers/Sewer_Room_01.glb'
OUTPUT = ROOT/'art/sewer/Greyhaven.glb'
PANELS = ['Floor','North','West','South','East']


def split_room():
    bpy.ops.import_scene.gltf(filepath=str(SOURCE))
    obj = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
    mesh = bmesh.new()
    mesh.from_mesh(obj.data)
    # Blender XY is Godot X,-Z. Fit the interior faces to the existing
    # 16 m collision shell and put the tile tops on the locomotion plane.
    for v in mesh.verts:
        x,y,z = v.co
        v.co = (20.6*x,18.3*y,20*(z-.00825) if z>.009 else min(0,20*(z-.008)))
    for normal,height in [((0,0,1),.115),((1,1,0),0),((1,-1,0),0)]:
        bmesh.ops.bisect_plane(mesh,geom=list(mesh.verts)+list(mesh.edges)+list(mesh.faces),
                               dist=.00001,plane_co=(0,0,height),plane_no=normal)
    for face in mesh.faces:
        x,y,z = face.calc_center_median()
        face.material_index = 0 if z<.115 else 1+[y,-x,-y,x].index(max(abs(x),abs(y)))
    for i,name in enumerate(PANELS):
        piece = mesh.copy()
        bmesh.ops.delete(piece,geom=[f for f in piece.faces if f.material_index!=i],context='FACES')
        for f in piece.faces:
            f.material_index=0
        data = bpy.data.meshes.new(name)
        piece.to_mesh(data)
        piece.free()
        data.materials.append(obj.data.materials[0])
        bpy.context.collection.objects.link(bpy.data.objects.new(name,data))
    mesh.free()
    bpy.data.objects.remove(obj,do_unlink=True)


def material(name,color,metallic):
    mat=bpy.data.materials.new(name)
    mat.diffuse_color=(*color,1)
    mat.metallic=metallic
    mat.roughness=.53
    return mat


def block(pos,size,mat,angle=0,sides=0):
    transform=Matrix.Translation(pos) @ Matrix.Rotation(angle,4,'Z') @ Matrix.Diagonal((*size,1))
    start=len(bm.faces)
    if sides:
        bmesh.ops.create_cone(bm,cap_ends=True,segments=sides,radius1=.5,radius2=.5,depth=1,matrix=transform)
    else:
        bmesh.ops.create_cube(bm,size=1,matrix=transform)
    bm.faces.ensure_lookup_table()
    for f in bm.faces[start:]:
        f.material_index=mat


def ring(radius,width,h,mat,count=64):
    for i in range(count):
        a=tau*i/count
        block((radius*cos(a),radius*sin(a),h),(width,tau*radius/count*.982,.015),mat,a)


def detail(name):
    global bm
    bm=bmesh.new()
    if name=='Cellar':
        # Cast-iron inspection grate with brass retainers.
        block((0,0,.009),(2.98,2.98,.014),0,sides=64)
        for i in range(-9,10):
            length=2*sqrt(1.42**2-(i*.145)**2)
            block((i*.145,0,.032),(.073,length,.033),1)
        for y in [-.76,.76]:
            block((0,y,.057),(2.39,.077,.022),1)
        ring(1.47,.19,.047,1)
        ring(1.62,.038,.023,2)
        for i in range(16):
            a=tau*i/16
            block((1.47*cos(a),1.47*sin(a),.067),(.089,.089,.03),2,sides=8)
    elif name=='Gallery':
        # Paired low conduits trace the feed to each of the two pump wheels.
        for side in (-1,1):
            for x in (3.77,3.98):
                block((side*x,0,.029),(.135,16,.068),1)
                for j in range(-7,8,2):
                    block((side*x,j,.062),(.18,.15,.057),2)
            for y in (-4,0,4):
                block((side*3.88,y,.085),(.67,.128,.024),2)
    elif name=='Store':
        # Two loading decks, with staggered joints and riveted straps.
        for side in (-1,1):
            for i in range(10):
                x=side*(4.7+i*.323)
                cut=(i%3-1)*.84
                for a,b in [(-7.93,cut),(cut,7.93)]:
                    block((x,(a+b)/2,.027),(.31,b-a-.026,.055),3+i%2)
                for y in (-6.25,-2,2,6.25):
                    block((x,y,.078),(.047,.047,.03),2,sides=8)
            for y in (-6.25,-2,2,6.25):
                block((side*6.15,y,.059),(3.25,.134,.02),1)
    elif name=='Aqueduct':
        for r,w in [(1.08,.085),(1.24,.033),(3.62,.082),(3.78,.036)]:
            ring(r,w,.014,2,96)
        for i in range(24):
            a=tau*i/24
            length=2.19 if i%2==0 else 1.33
            r=1.29+length/2
            block((r*cos(a),r*sin(a),.016),(length,.052,.022),2,a)
            block((3.7*cos(a),3.7*sin(a),.026),(.19,.19,.037),2,a+tau/8)
    data=bpy.data.meshes.new(name)
    bm.to_mesh(data)
    bm.free()
    for mat in finishes:
        data.materials.append(mat)
    bpy.context.collection.objects.link(bpy.data.objects.new(name,data))


if '--export' not in sys.argv:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    split_room()
    finishes=[material('Recess',(.008,.012,.014),.1),material('Iron',(.10,.12,.12),.68),
              material('Bronze',(.43,.236,.071),.63),material('Oak',(.153,.073,.035),0),
              material('OakDark',(.109,.052,.024),0)]
    for name in ['Cellar','Gallery','Store','Aqueduct']:
        detail(name)
    # Show just one insert on opening the editable source.
    for name in ['Gallery','Store','Aqueduct']:
        bpy.data.objects[name].hide_set(True)
        bpy.data.objects[name].hide_render=True
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.region_3d.view_distance=31
            area.spaces.active.shading.color_type='TEXTURE'
    if '--save' in sys.argv:
        bpy.ops.wm.save_as_mainfile(filepath=str(Path(sys.argv[sys.argv.index('--save')+1]).resolve()),compress=True)

# The game reuses the source GLB's embedded material on all five panels.
# Strip textures only from the export, leaving the editable file intact.
for name in ['Cellar','Gallery','Store','Aqueduct']:
    bpy.data.objects[name].hide_set(False)
    bpy.data.objects[name].hide_render=False
for name in PANELS:
    bpy.data.objects[name].data.materials.clear()
    # Tripo stores all three material maps on TEXCOORD_1. Godot expects UV0
    # when applying the material to a separate mesh.
    layers=bpy.data.objects[name].data.uv_layers
    if len(layers)==2:
        layers.remove(layers[0])
bpy.ops.export_scene.gltf(filepath=str(OUTPUT),export_format='GLB',export_animations=False,
                          export_texcoords=True,export_image_format='NONE')
