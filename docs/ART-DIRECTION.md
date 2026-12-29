# Art direction

Use the [visual studies](concepts/README.md) for the target look and the [v0.9 frame](screenshots/v0.9-cellar.png) for the current prototype. Keep the 45° diagonal camera and 37° combat pitch in mind when judging silhouettes.

## Greyhaven

Wet slate, tarnished brass, reflected jade water and warm lanterns mark the route through the sluice. Use the broken ring motif on mechanisms and equipment. Leave clear stone around the fighting area. Show corruption sparingly in black crystal deposits.

### The drowned watch · v0.9

[Hero lineup](screenshots/v0.9-heroes.png) · [Sentinel detail](screenshots/v0.9-sentinel.png) · [Sluice](screenshots/v0.9-sluice.png)

The combat rooms share a stone arcade and a broken brass inlay. The Cellar uses red standards and cooper’s casks, the Gallery has moving machinery, the Store has stacked cargo, and the Aqueduct has a ring of candles. Keep the floor markings dimmer than a sentinel’s attack warning.

The hero and sentinel close-ups are staged in-engine. The game remains solo. The current character faces, folded cloth and individual locks are generated meshes with rigid joints. Garments can intersect limbs in motion. Rebuild all models and portraits from the project root using Blender 4.3.2 and Godot 4.8. The portrait step requires a graphical display and overwrites the three portrait PNGs.

```sh
blender -b --factory-startup --python-exit-code 1 --python art/source/durgan.py
blender -b --factory-startup --python-exit-code 1 --python art/source/companions.py
blender -b --factory-startup --python-exit-code 1 --python art/source/sentinel.py
godot --headless --import
godot --fixed-fps 60 --script art/source/portraits.gd
godot --headless --import
```

### Floodgates · v0.8

[Forward+ game view](screenshots/v0.8-sluice.png) · [Staged Durgan detail](screenshots/v0.8-durgan.png)

The Sluice keeps a 30° downward view at both zoom levels. Combat rooms keep a 37° downward view. Other rooms used 50° in v0.8. Both F8 settings use the same camera. The two bulkheads share the existing room collision. Ambient occlusion, fog, lamps and moving water separate the playable area from the darker lower cistern. F8 changes the scenery and its lighting, keeping the renderer and character models fixed.

The [texture sources and license](../art/masonry/README.md) cover the scanned-looking brickwork and cobbles. The dwarf retains the original rigid joints with new smooth shading, swept hair and beard strands, folded mantle, fur collar and pauldron inlays. The close-up uses a staged camera and hidden HUD. Final anatomy and animation polish remain open.

### Sluice material study · v0.7

[In-engine view](screenshots/v0.7-sluice.png) · [Earlier room](screenshots/v0.6-sluice.png)

Use F7 to start a new Sluice preview and F8 for the original room at the same angle. The water and wet highlights are stylized shader effects. The main mechanism, channels, lamp cages and floor plates use repeated meshes batched by material. Floor collision stays on the shared shell.

Regenerate the two seamless 1024 px maps with `python3 art/source/slate.py` using NumPy, SciPy and Pillow. The game uses the checked-in textures directly. Flags stores tangent normal XY and stone brightness. Mineral stores rock strata, fine grain and broad damp patches. Keep the packed maps in linear space with mipmaps enabled.

## Heroes and combat

Durgan reads as a broad teal silhouette with a copper beard, round shield and square hammer. Preserve Kael’s green cloak and longbow and Elyndra’s fair complexion, silver braid, ivory collar and indigo coat. Compare all three at gameplay scale before adding small details.

Keep the local hero above compact companion panels at upper left. Reserve red for danger and health, amber for Rage and blue for shield contact. Pair colours with shape, movement or text. The attack arc brightens before impact and a successful parry interrupts the swing. Check these cues over both dark stone and brightly lit water.

## Hero lineup

[In-engine comparison](screenshots/v0.9-heroes.png)

Kael’s mantle and angular longbow identify him from behind. Elyndra’s pale braid, split indigo coat and crystal staff distinguish her from the ranger. Their HUD portraits use head-and-shoulders renders of the same meshes. Run the following in the project root to regenerate both GLBs. All three builds share the primitives in `art/source/meshkit.py`.

```sh
blender -b --factory-startup --python-exit-code 1 --python art/source/companions.py
godot --headless --import
```

## Durgan model

[In-engine close-up](screenshots/v0.3-durgan.png) · [Combat view](screenshots/v0.3-combat.png)

The first model uses faceted surfaces, vertex colours and rigid articulated meshes. The proportions target a 140 cm dwarf and a 115 cm hammer. Check the shield silhouette from the front and the copper hair and teal mantle from the rear. The concept painting remains the long-term material and detail reference.

Godot imports the committed GLB directly. Blender is only needed to change the source geometry. To regenerate from the repository root with Blender 4.3.2, run the following command and then reimport in Godot.

```sh
blender -b --factory-startup --python-exit-code 1 --python art/source/durgan.py
godot --headless --import
```

Keep mesh node names, parent relationships and joint pivots in sync with `art/durgan.gd`. Run the model and combat checks before committing a rebuilt GLB.
