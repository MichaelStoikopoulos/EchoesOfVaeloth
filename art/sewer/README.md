# Greyhaven sewer rooms

The project owner supplied [Sewer_Room_01.glb](../preview/environment/sewers/Sewer_Room_01.glb) in commit `b5c1173`. Its metadata identifies Tripo. This source mesh and its textures remain unchanged. The Blender file and runtime kit are derivatives for this project. The upload had no separate license file. Keep the generation license on record before distributing a build.

## Play

Press F5 to [explore Greyhaven](../../README.md#greyhaven-playtest). Edit the room centers, radii and axis-aligned links in `game/sewer_layout.gd`. The map and world use the same coordinates. Keep room footprints apart and leave space for each passage.

## Edit

Open [Greyhaven.blend](../source/Greyhaven.blend) in Blender 4.3.2. Floor and the four wall panels form the original shell. North supplies the walkable arch. Passage and Paving are cropped wall and tile sections for the connecting halls. Each wall has a matching Base object for camera cutaways. These extra parts are hidden in the Blender viewport. Preserve object names, origins and UV layers. The exporter makes the second UV layer primary for Godot and omits the duplicate textures.

`art/sewers.gd` reuses the supplied stone material and builds invisible physics shapes separately. Update those shapes and the Base pieces if you change the panel dimensions.

After saving changes in Blender, export from the repository root with the following commands.

```sh
blender -b art/source/Greyhaven.blend --python-exit-code 1 --python art/source/sewer.py -- --export
godot --headless --import
godot --headless --fixed-fps 60 --script tests/sewers.gd
```

Commit the editable file and the matching GLB. Godot needs only the checked-in assets for play.

To rebuild from the original mesh and Python definitions, use the command below. **This overwrites manual edits to both Greyhaven files.**

```sh
blender -b --factory-startup --python-exit-code 1 --python art/source/sewer.py -- --save art/source/Greyhaven.blend
```
