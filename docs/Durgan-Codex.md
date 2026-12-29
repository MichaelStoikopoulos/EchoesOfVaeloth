# Durgan Ironhand · Godot 4.8 integration trial

Use this note as a task prompt in a local Codex checkout of EchoesOfVaeloth. Keep the uploaded Tripo ZIP as the untouched source. The supplied Durgan_Base_2K.glb is a derivative for local testing. Confirm rights for the original generation before sharing or committing this binary. Keep this trial uncommitted.

## What was measured

Blender 4.3.2 read one skinned mesh and one material. The FBX contained 7,199 source vertices, 6,621 quads and 1,125 triangles, giving 14,367 triangles after export. UV and shading seams increase the GLB to 8,519 vertex records. All original vertices have normalized weights with one to four influences. There are 65 Mixamo-style bones rooted at mixamorig:Hips and 52 weighted groups. No animation clips were included.

The imported FBX stood 0.97475 m high. The GLB is already scaled to 1.40 m, feet on the floor, Y up, face toward +Z. One UV set and embedded 2K base colour, tangent normal and packed metallic/roughness maps. The master has four 4K JPG maps. Blender re-import confirmed the height, triangle count and bone count. Rotating the head, both forearms, hands and lower legs independently displaced vertices. No game animation has been validated.

## First task for Codex

1. Read the GDD, README, art/durgan.gd, art/articulated.gd and the weapon switching logic in art/secondary.gd. Preserve main.tscn and the existing hero. Work in a separate preview scene with a copy of the GLB under art/preview/. Do not overwrite art/durgan.glb.
2. Import at scale 1. Find the actual Skeleton3D, mesh, skin and imported bone names. Godot may sanitize names. Assert 65 bones, valid skin, a floor-aligned stance and about 1.40 m visible mesh height. Compare facing to the current combat direction and rotate the visual parent only if necessary.
3. Preview at the normal camera and close up. Check shoulders, finger separation, beard and knees. Blender detected 27 non-manifold edges in the source. Inspect these in Edit Mode before attempting repairs. Preserve UVs and weights. Check skin highlights in the cellar before changing the roughness map. The exported material covers the whole body.
4. Test head turn, elbow bend, knee bend and an in-place walk. Use a matching rig or remap a humanoid clip, checking the A-pose and foot contact. No built-in clips are expected. Do not drive the gameplay collider from the skeleton.
5. The existing Durgan requires Hammer and LeftForearm/Shield nodes and uses procedural rigid transforms. The new skinned mesh has neither attachment. Create a separate visual adapter with BoneAttachment3D on the right hand for the hammer and left forearm for the shield. Use independent weapon scenes or copies of the original props. Test the two-handed warhammer grip and trail. Preserve attack contact at swing = 1, block, hit timing, swap and all physics.
6. Keep clothing on the base mesh for this test. Armour, gloves, boots and helmet need fitted pieces and a plan for hiding covered geometry. Test the beard against a chest plate. Run README checks and report observed results, any missing props and untested interactions before proposing a gameplay swap.
