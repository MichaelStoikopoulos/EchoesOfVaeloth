# Art direction

Use the [visual studies](concepts/README.md) for the target look and the [v0.9 frame](screenshots/v0.9-cellar.png) for the current prototype. Keep the 45° diagonal camera and 37° combat pitch in mind when judging silhouettes.

## Playable heroes

The project owner supplied four rigged characters and starter weapons in commits `1f44638` and `0940a6d`. The original files live in `art/preview/characters/` and `art/preview/weapons/`. Godot imports the embedded textures directly. The portraits in `art/portraits/` are Godot renders of those same characters. The new package includes no separate license statement. Confirm commercial and redistribution terms before distributing a build. The earlier Tripo confirmation covers `Durgan_BeardFix.glb`.

| Hero | Mesh | Rest height | Equipment |
| --- | --- | --- | --- |
| Durgan | DurganV2 | 1.40 m | Hammer and shield, battle axe |
| Kael | Human | 1.85 m | Longbow, greatsword |
| Elyndra | Elf | 1.78 m | Staff, blue longsword |
| Nyssara | DarkElf | 1.72 m | Two red daggers, two red short swords |

Each character uses a 65-bone skeleton. Keep the Mixamo names and local +Z forward direction. The original GLBs stay unchanged. Godot samples separate animation libraries, then applies joint constraints to the live skeletons. Follow the [starter weapon notes](../art/preview/weapons/README.txt) for grip axes and pivots. The playable bow uses the unstrung mesh with a procedural string. The rigid longbow is reserved for display. Check both palms on two-handed weapons and check blade alignment on both lateral swings.

The 68 actions in `art/source/HeroActions.blend` are original project work generated with Blender 4.3.2 and `art/source/actions.py`. They include static poses and shared foot curves. No third-party clips or motion capture are required. The file contains four control armatures. To inspect a hero, select its armature, hide the others and choose an action in the Action Editor. Check the skinned result in Godot.

- MainGrip and OffGrip drive weapon position and rotation. Two-handed sets use MainGrip as the midpoint and the weapon marker for spacing.
- Durgan’s axe uses OffGrip position for stance width, knee turnout and stagger. Its rotation rolls the blade about the handle. The cutting edge points along local −X. After changing a cut, update the OffGrip roll to follow the head’s path through contact. The generator does this in `key_axe_edge()`.
- RightPalm and LeftPalm store hand orientation and elbow pole direction. Root holds the hip offset and torso turn. The Step actions use WalkBoot and RunBoot for foot recovery.
- Walk and Run loop from frame 0 to 32. Attack clips span frames 0 to 64 with contact at 32. The fighter sets playback speed and damage timing. Keep keys on even frames for the two-frame bake interval.
- Godot handles foot planting, weight transfer, joint reach, finger curls and grip corrections. Check both sides in motion and run the stride, wrist, roster and Ironhand tests after editing.

Save the Blender file and rebake the four libraries from the repository root with this command.

```sh
blender -b --factory-startup --python-exit-code 1 --python art/source/actions.py -- --export
```

Omitting `-- --export` rebuilds the rigs and actions from the Python keys and character measurements. **This overwrites the Blender file and any manual edits.** Commit the source and matching libraries together.

To regenerate the four 320 × 320 portraits, run the following from the project root with a graphical display after import. This overwrites the PNGs in `art/portraits/`.

```sh
godot --rendering-method gl_compatibility --fixed-fps 60 --script art/source/portraits.gd
godot --headless --import
```

The Blender instructions below cover the earlier rigid models.

## Greyhaven

Wet slate, tarnished brass, reflected jade water and warm lanterns mark the route through the sluice. Use the broken ring motif on mechanisms and equipment. Leave clear stone around the fighting area. Show corruption sparingly in black crystal deposits.

### The drowned watch · v0.9

[Hero lineup](screenshots/v0.9-heroes.png) · [Sentinel detail](screenshots/v0.9-sentinel.png) · [Sluice](screenshots/v0.9-sluice.png)

The combat rooms share a stone arcade and a broken brass inlay. The Cellar uses red standards and cooper’s casks, the Gallery has moving machinery, the Store has stacked cargo, and the Aqueduct has a ring of candles. Keep the floor markings dimmer than a sentinel’s attack warning.

The hero and sentinel close-ups are staged in-engine. The game remains solo. The original character faces, folded cloth and individual locks are generated meshes with rigid joints. Garments can intersect limbs in motion. Rebuild the original rigid models from the project root using Blender 4.3.2 and Godot 4.8.

```sh
blender -b --factory-startup --python-exit-code 1 --python art/source/durgan.py
blender -b --factory-startup --python-exit-code 1 --python art/source/companions.py
blender -b --factory-startup --python-exit-code 1 --python art/source/sentinel.py
godot --headless --import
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

## Entrance goblin

The owner supplied `art/preview/mobs/Goblin_Base.glb` in commit `bb8c865`. The rig and embedded textures are unchanged. The source has no separate license notice. Keep the generation and redistribution terms on file before distributing a build.

Run `blender -b --factory-startup --python-exit-code 1 --python art/source/goblin.py` from the repository root to regenerate the original Idle, Scurry, Swipe, Flinch and Fall tracks in `art/motion/Goblin.tres`. Godot plays the baked library directly. The halfway point of Swipe is the damage frame. The rig faces local +Z and is scaled by 1.65 for a standing height of about 1.29 m.
