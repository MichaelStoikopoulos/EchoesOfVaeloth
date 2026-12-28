# Changelog

## v0.9.0 · The drowned watch

- Rebuilt all three playable meshes and portraits with new facial geometry, hair and fitted gear. Replaced the primitive sentinels with crested, armoured guards.
- Added vaulted combat halls, worn brass floor seals, moving dust, candle clusters, shadowed skylight and solid casks. Lowered the combat camera to 37°.
- Widened the Sluice races, added bridges and mooring chains, and tied the waterfall spray and reflected light to puzzle state.
- Added automated checks for the rig, portraits and hall replacement across the route.

## v0.8.0 · Greyhaven floodgates

- Enabled Forward+ with an OpenGL fallback. Rebuilt the Sluice around six gated arches with water, mist, moss, lanterns and a lower camera angle.
- Added seven free [MIT-licensed masonry textures](../art/masonry/README.md) from Godot’s demo projects.
- Rebuilt Durgan’s mantle, hair, beard and armour details on the existing rig. Updated character material wear.
- Extended benchmark checks for wall replacement, camera pitch and the cascades stopping when the puzzle is solved.

## v0.7.0 · Sluice visual benchmark

- Replaced the Sluice floor with normal-mapped slate and added moving jade water, brass mechanisms, warm lamps and three illuminated puzzle symbols.
- Added surface wear to the heroes and layered armour and weapon details to the sentinels. Collision and attack timing stay the same.
- Added F7 for a new preview and F8 for an in-place comparison with FPS and draw calls.

## v0.6.0 · Greyhaven dungeon

- Added the Sluice, Pump Gallery, Smugglers’ Store and Aqueduct to the Cellar run. Each combat area uses the prototype sentinels.
- Interact with E or A / Cross to travel, recover the crank, read the mural and operate the three gates.
- Added moving water, wheels, a shrine checkpoint, objective markers and an ending at the Sanctuary gate.
- Retry after death within a run. Disk saves, treasure, the chapel and the Gatekeeper fight remain future work.

## v0.5.0 · Weapon switching

- Q or LB / L1 switches sets in combat. Each hero keeps their resources, cooldowns and defence.
- Durgan gains a two-handed warhammer with a weaker sustained guard. Kael gains a greatsword and Elyndra gains a sword that restores Mana on hit.
- Added original weapon geometry, animated grips, melee trails, equipped weapon labels and regression tests for swaps during attacks, evasion and projectile flight.

## v0.4.1 · Ranged aiming and balance

- Added a projected line and first-target marker using the same launch height, range and collision query as the projectile. Ranged mouse aim now follows the cursor at shot height.
- Kael and Elyndra must stop to fire. Stepping during windup cancels the shot without spending resources.
- This playtest revises the GDD’s free basic attack rule for ranged weapons. Arrows cost 8 Stamina and bolts cost 10 Mana on release. The existing 1 Mana return per staff hit still applies. Melee remains free.
- Added Inspector settings under Greyhaven → Rules → Ranged weapons and a cost readout on the HUD.

## v0.4 · Kael and Elyndra

- Added two selectable solo heroes with original articulated models, animations, portraits and resource bars. Use 1–3 or Y / Triangle to start a new run.
- Added Kael’s longbow, Stamina recovery and dodge roll, plus Elyndra’s crystal bolts, Mana recovery and blink.
- Added automated encounter clears for both heroes and checks for defence, collision, selection and restart.

## v0.3 · Durgan Ironhand

- Replaced the dwarf’s primitive geometry with an original articulated model, copper braids, a split mantle, plate armour, a bound hammer and a brass-ringed shield.
- Added idle breathing, directional stepping, raised guard, alternating swings and an overhead finisher. Damage, input timing and collision shapes remain unchanged.
- Added an optional closer camera distance on Z or right stick click. The default view still covers the full encounter.
- Added dressed stone, contact shadows, subtle torch flicker and a warm rim light to the test cellar.

## v0.2 · Combat and movement

- Added acceleration, braking, smooth turning, configurable stick response and camera follow.
- Added a three-strike hammer chain, attack slowdown, a raised shield, timed blocks, stagger, knockback and Rage.
- Added three sentinels with detection, committed attack arcs and recovery. The room clears when the last falls.
- Added swing trails, sparks, impact pauses, hit flashes, floating damage and fall animations.
- Added an original Durgan portrait, amber Rage meter, loadout text and locked spell indicator to the upper-left party HUD.
- Added combat regression tests and an automated full-room fight.

## v0.1 · First playable

- Established the Godot Compatibility project, solo room, controller and keyboard input, tracking camera, basic combat, health panels and restart.
- Added hero, environment and party HUD concept paintings.
