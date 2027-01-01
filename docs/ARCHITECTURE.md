# Prototype architecture

`main.tscn` starts Greyhaven. The session owns party slots, enemies, camera and the combat clock. One local hero is playable. The scene tree keeps the selected hero through encounter restarts. There are four hero choices and three input slots. Joining, replication and remote authority remain future work.

## Greyhaven route

`game/sewer_layout.gd` defines the graph used by both `game/sewer_map.gd` and `art/sewers.gd`. Rooms, connecting passages and their colliders are built together at startup. The roof in `art/sewer_roof.gd` follows the same footprints. Walls stay visible through rotation. The hero overlay in `art/occluded.gdshader` uses reconstructed view-space depth to show only obscured fragments. Walking through an arch never changes scenes.

`tests/fixtures/encounter.tscn` hosts the previous encounter route, checkpoint logic and `game/dungeon.gd` puzzles for regression tests. It inherits the playable session’s hero simulation and camera controls.

## Physics tick

1. `game/local_input.gd` converts keyboard, pointer or controller state to world-space movement and aim, fire mode, attack, block and an optional turn multiplier. Local ranged attacks require fire mode. The guide follows aim until the fighter commits a shot. A future remote input source can supply the same command shape.
2. `game/session.gd` advances heroes, then gives alerted sentinels commands toward the nearest living hero. It passes only opposing targets to each fighter.
3. `game/fighter.gd` owns per-actor timers, HP, Rage and velocity. An attack commits to its direction, checks a cone once at contact and recovers. A perfect block or heavy strike can interrupt a sentinel. Shared `game/combat_rules.gd` settings hold tuning values only.
4. A fighter emits an impact signal. The session briefly holds simulation ticks while the UI and presentation continue. Restart remains available. The camera tracks the party and the HUD reads current values.

## Weapon sets

A melee attack consumes its follow-up window at windup. At contact, one or more successful strikes reopen that window for the next input. The first two Blender actions alternate on hits. A miss leaves the current animation intact and resets the next swing to the left. The draft third-hit finisher is unused.

The optional `swap` command is a single press. Each fighter queues its own change through windup or evasion. Switching clears the melee follow-up window and updates the weapon stats while the original recovery timer keeps ticking. `uses_energy` identifies Kael and Elyndra in either set. `ranged` describes only their current attack. Shots store damage at release so a later swap cannot alter a bolt’s damage or Mana return.

`art/ironhand/model.gd` drives all four playable skeletons. `hero_pose.gd` blends the Blender control clips in `art/motion/` using the step cycle and attack clock. `stride.gd` samples the boot curves during recovery and holds each planted foot against world movement. The model adjusts a shared grip to fit the reach of both arms before solving elbows and fingers. `equipment.gd` mounts the selected character’s two sets once, using the supplied off-hand markers. The classic fallback uses `art/secondary.gd`.

Nyssara uses the same contact timing as other melee heroes. Her paired blades count as one attack per swing. The directional Shadow Step shares the blink collision sweep and uses its own recovery timer.

## Ranged combat

Kael and Elyndra raise their weapons in fire mode. The bowstring tracks the drawing hand until release. The fighter emits a shot at release. The session advances each shot along a swept line before sentinel AI runs. Layer 1 includes enemies and stone, layer 2 holds the party and layer 3 also marks solid world geometry for blink sweeps. A blink checks for a clear landing after the wall sweep.

## Presentation and tests

In the test fixture, `art/cellar.gd` creates the room and static colliders. `art/figure.gd` provides the sentinel model and shared hit, fall and trail effects. The classic Durgan subclass in `art/durgan.gd` poses the GLB hierarchy using local movement and normalized attack progress. At progress 1 the hammer reaches the target direction. A two-segment leg solve places each boot, and the arms carry the shield and hammer independently of the collider. `art/impact.gd` creates transient labels and sparks. The HUD displays portraits rendered from the four playable meshes. `art/dungeon_kit.gd` batches repeated geometry and supplies the cutaway perimeter and lighting for `art/hall.gd` and `art/sluice.gd`. The F8 comparison is confined to the fixture. Concept art and documentation screenshots have separate Godot import exclusions.

Run the [README checks](../README.md) after changes. Smoke tests cover integration and party panel order. Combat tests check individual timing rules, then drive a fresh encounter through the same command interface used by local input.
