"""Run in Blender 4.3 from the repository root. See art/sewer/README.md."""
from pathlib import Path
import sys
import bpy
import bmesh

ROOT = Path.cwd()
SOURCE = ROOT/'art/preview/environment/sewers/Sewer_Room_01.glb'
OUTPUT = ROOT/'art/sewer/Greyhaven.glb'
PANELS = ['Floor','North','West','South','East']


WALLS = PANELS[1:] + ['Passage']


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
    for i,name in enumerate(PANELS + ['Passage','Paving']):
        source = {'Passage':3, 'Paving':0}.get(name,i)
        piece = mesh.copy()
        bmesh.ops.delete(piece,geom=[f for f in piece.faces if f.material_index!=source],context='FACES')
        # Cut tile and arcade strips from the original mesh for corridors.
        # Remove the raised skirt so there is no lip at an open threshold.
        if name in ('Floor','Passage','Paving'):
            bounds = {'Floor':(7.5,7.5),'Passage':(2.85,None),'Paving':(1.7,3.0)}[name]
            for axis,limit in enumerate(bounds):
                if limit is None:
                    continue
                for sign in (-1,1):
                    normal = (sign,0,0) if axis==0 else (0,sign,0)
                    point = tuple(n*limit for n in normal)
                    bmesh.ops.bisect_plane(piece,geom=list(piece.verts)+list(piece.edges)+list(piece.faces),
                                           plane_co=point,plane_no=normal,clear_outer=True,dist=.00001)
        for v in piece.verts:
            if name=='Floor':
                v.co.x *= 8.8/7.5
                v.co.y *= 8.8/7.5
            elif name=='Passage':
                v.co.y += 8.15
            elif name=='North':
                # Broaden the existing arched opening for two-way travel.
                x=abs(v.co.x)
                if x < 7:
                    v.co.x *= 1 + .65*min(1,(7-x)/5.5)
            if source:
                v.co.z -= .125
        for f in piece.faces:
            f.material_index=0
        if name in WALLS:
            # Keep a low masonry edge when the full panel obscures the player.
            base = piece.copy()
            bmesh.ops.bisect_plane(base, geom=list(base.verts)+list(base.edges)+list(base.faces),
                                   plane_co=(0,0,.42),plane_no=(0,0,1),clear_outer=True)
            low = bpy.data.meshes.new(name+'Base')
            base.to_mesh(low)
            base.free()
            low.materials.append(obj.data.materials[0])
            bpy.context.collection.objects.link(bpy.data.objects.new(low.name,low))
        data = bpy.data.meshes.new(name)
        piece.to_mesh(data)
        piece.free()
        data.materials.append(obj.data.materials[0])
        bpy.context.collection.objects.link(bpy.data.objects.new(name,data))
    mesh.free()
    bpy.data.objects.remove(obj,do_unlink=True)



if '--export' not in sys.argv:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    split_room()
    for name in ['Passage','Paving'] + [w+'Base' for w in WALLS]:
        bpy.data.objects[name].hide_set(True)
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            area.spaces.active.region_3d.view_distance=31
            area.spaces.active.shading.color_type='TEXTURE'
    if '--save' in sys.argv:
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(Path(sys.argv[sys.argv.index('--save')+1]).resolve()),compress=True)

# The game reuses the original stone material. Only export the mapped UVs.
for name in PANELS + ['Passage','Paving'] + [w+'Base' for w in WALLS]:
    obj=bpy.data.objects[name]
    obj.hide_set(False)
    obj.data.materials.clear()
    if len(obj.data.uv_layers)==2:
        obj.data.uv_layers.remove(obj.data.uv_layers[0])
bpy.ops.export_scene.gltf(filepath=str(OUTPUT),export_format='GLB',export_animations=False,
                          export_texcoords=True,export_image_format='NONE')
