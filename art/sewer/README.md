# Greyhaven sewer rooms

The project owner supplied [Sewer_Room_01.glb](../preview/environment/sewers/Sewer_Room_01.glb) in commit `b5c1173`. Its metadata identifies Tripo. This source mesh and its textures remain unchanged. The Blender file and runtime kit are derivatives for this project. The upload had no separate license file. Keep the generation license on record before distributing a build.

## Play

Press F5 to enter the Cellar. Follow the [Greyhaven route](../../README.md#greyhaven-playtest) using E or controller A after each fight. The existing Sluice puzzle connects four variations of the room. Travel loads one encounter at a time.

| Area | Blender insert | In-game landmarks |
| --- | --- | --- |
| Cooper’s Cellar | Iron inspection grate | Red banners, casks, shrine |
| Pump Gallery | Paired bronze-bound conduits | Turning pumps, flowing channels, mural |
| Smugglers’ Store | Two plank loading decks | Stacked crates, west crank |
| Aqueduct | Bronze sun inlay | Drained channels, crystals, Sanctuary gate |

## Edit

Open [Greyhaven.blend](../source/Greyhaven.blend) in Blender 4.3.2. The Outliner contains the common Floor and four independent wall panels. Only the Cellar insert is visible initially. Hide it and show Gallery, Store or Aqueduct to work on another variation. Keep the object names and origin. The material uses the second UV layer of the supplied model. The exporter makes that layer the primary UV for Godot and omits the duplicate stone textures.

The runtime turns the shell to position the arch, attaches the original stone material, lights and decorations, and hides camera-facing panels. The inserts are shallow visual details. The common 16 m square collision boundary, encounter positions and interactable props remain in Godot. Adjust collision and encounter placement there if the footprint changes.

After saving changes in Blender, export from the repository root with the following commands.

```sh
blender -b art/source/Greyhaven.blend --python-exit-code 1 --python art/source/sewer.py -- --export
godot --headless --import
godot --headless --fixed-fps 60 --script tests/art.gd
godot --headless --fixed-fps 60 --script tests/orbit.gd
godot --headless --fixed-fps 60 --script tests/dungeon.gd
```

Commit the editable file and the matching GLB. Godot needs only the checked-in assets for play.

To rebuild from the original mesh and Python definitions, use the command below. **This overwrites manual edits to both Greyhaven files.**

```sh
blender -b --factory-startup --python-exit-code 1 --python art/source/sewer.py -- --save art/source/Greyhaven.blend
```
