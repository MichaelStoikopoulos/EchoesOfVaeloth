# Greyhaven sewer rooms

The project owner supplied [Sewer_Room_01.glb](../preview/environment/sewers/Sewer_Room_01.glb) in commit `b5c1173`. Its metadata identifies Tripo. This source mesh and its textures remain unchanged. The Blender file and runtime kit are derivatives for this project. The upload had no separate license file. Keep the generation license on record before distributing a build.

## Play

Press F5 to [explore Greyhaven](../../README.md#greyhaven-playtest). Edit the room centers, radii and axis-aligned links in `game/sewer_layout.gd`. The map and world use the same coordinates. Keep room footprints apart and leave space for each passage.

## Edit

Open [Greyhaven.blend](../source/Greyhaven.blend) in Blender 4.3.2. Floor and the four wall panels form the original shell. North supplies the walkable arch. Passage and Paving are cropped wall and tile sections for the connecting halls. The archived Base objects are hidden in Blender and unused during play. Preserve object names, origins and UV layers. The exporter makes the second UV layer primary for Godot and omits the duplicate textures.

`art/sewers.gd` reuses the supplied stone material and builds invisible physics shapes separately. The cutaway roof in `art/sewer_roof.gd` uses the very same material, with mirrored UVs from the outside wall of Passage. Its lighting layer receives ambient light to keep the roof in shadow. Update the roof cuts and collision shapes together when changing wall dimensions. If the source is unwrapped again, update the BRICK rectangle in the original 2048 × 2048 atlas coordinates.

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
