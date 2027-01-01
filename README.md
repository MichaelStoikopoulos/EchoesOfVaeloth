# Echoes of Vaeloth · v0.9.0

Explore Greyhaven’s sewers as one of four solo heroes. F5 opens in room 1 with Durgan. **Choosing a hero starts a fresh run.** Restart keeps your selection until you quit.

| Key | Hero | Starting set | Alternate set | Defence |
| --- | --- | --- | --- | --- |
| 1 | Durgan Ironhand | Hammer + shield | Battle axe | Frontal block |
| 2 | Kael Thornwood | Longbow · 8 Stamina per arrow | Greatsword | Roll for 20 Stamina |
| 3 | Elyndra Vael | Crystal staff · 10 Mana per bolt | One-handed sword | Blink for 15 Mana |
| 4 | Nyssara | Paired daggers | Paired short swords | Shadow Step |

[Previous hero designs](docs/screenshots/v0.9-heroes.png) · [Durgan and a sentinel](docs/screenshots/v0.9-sentinel.png)

Both images are staged in Godot. Co-op and AI companions are future work.

## Combat feedback

One goblin waits in the entrance chamber. Approach to trigger its scurry and watch for the windup before its claw swipe. Press R or Start to replay the encounter. For the archived sentinel playtests, open `tests/fixtures/encounter.tscn` and press F6.

Hold attack in empty space to repeat the left slash. Against a sentinel, consecutive hits alternate left, right, left, right. Turn away for one swing and the next attack starts left again. Tap block just before contact for a sharper clash and a stronger controller pulse. Try blocking immediately after swinging with both Durgan sets. Compare arrow splinters with the staff’s blue ring.

Select **Feedback** in `main.tscn` to adjust **Sound Level**, **Footstep Level**, **Vibration** and **Shake Metres** independently. Zero disables each effect. Rumble requires a compatible controller and active gamepad input. [Sound sources and regeneration](art/audio/README.md)

## Launch

Import the root `project.godot` in Godot 4.8 Standard and press **F5**. Alternatively run `godot --path .` after import with a graphical display. The project uses Forward+ on desktop and allows OpenGL fallback. Run `godot --rendering-method gl_compatibility --path .` to force the lighter renderer. The editor viewport is mostly empty before play.

| Action | Keyboard and mouse | Controller 0 |
| --- | --- | --- |
| Move | WASD | Left stick |
| Face | Aim at the torso for ranged shots or the floor for melee | Left stick |
| Rotate camera left or right | Left / right arrows | Right stick left / right |
| Tilt within 48°–58° | Up / down arrows | Right stick up / down |
| Choose hero and restart | 1 / 2 / 3 / 4 | Y / Triangle cycles |
| Swap weapon | Q | LT / L2 |
| Attack / fire | Left click | X / Square |
| Hold fire mode (bow or staff) | Right mouse button | RB / R1 |
| Spell (reserved) | — | RT / R2 |
| Block / roll / blink / Shadow Step | Space | LB / L1 |
| Toggle close view | Z | Right stick click |
| Toggle sewer map | Tab | Back / View |
| Restart | R | Start |

## Greyhaven playtest

The [Blender sewer kit](art/sewer/README.md) uses the supplied room for every wall, archway and floor. All chambers and passages exist together from startup. Walk through an open arch to continue. Beyond the first goblin, the chambers remain empty for layout testing.

1. Toggle **Tab / Back**. The map stays north up as you rotate the camera. The cyan dot follows your hero. The 15 numbered rooms connect through unnumbered junctions.
2. Walk north from 1 through 2 to 4, then turn west. Try both routes to 5, including the loop through 6. Follow 7 north and turn east towards 8.
3. Explore the loop by 9. Return to 8 and head north through 10 to 11. Check the three branches towards 13, 14 and 15.
4. Rotate the camera under an arch. The perspective view starts at 53° downward and allows 5° of tilt either way. Walls stay at full height. Turn the camera to see around them. A faint silhouette tracks your hero behind masonry. Check backtracking with each weapon equipped.

## Windows • Watch and Play

This optional launcher automatically runs code from **anyone who can push to main**. Use it only with a trusted repository and a clean playtest checkout. Save your work and close editors using that checkout first. Unsaved editor changes are invisible to Git.

1. In GitHub Desktop, switch to main and pull once to get the launcher. Choose **Repository → Show in Explorer**.
2. Double-click **Watch and Play.cmd** once per playtest session. Select the extracted Godot 4.8 Standard executable if prompted. To skip the chooser, set the Windows user variable `GODOT_EXE` to its full path or put `godot.exe` on PATH.
3. Leave one launcher window open. It fetches main, fast-forwards if needed, imports assets and launches the game. Close the game when done. The watcher then checks immediately and every 30 seconds while idle. It runs each new tip once and leaves an active game alone. Close the launcher window to stop.

The watcher pauses on a different branch, local commits, tracked changes or untracked files. Resolve these yourself or use a separate clean clone. It never stashes, resets or force-pulls. If fetch fails, make sure Git for Windows can run `git fetch origin` in the checkout. Private repositories may need Git Credential Manager sign-in separately from GitHub Desktop. F5 works independently of the launcher.

## Movement playtest

Compare all four heroes moving forward at full speed, then use a light stick tilt to walk. Durgan plants his boots wide and shifts his weight under the hammer and shield. Kael pumps his free arm and carries the bow outside his knee. Elyndra keeps her head high and staff steady. Nyssara takes quick, low steps with her blades near her hips. Rotate the camera to check the silhouette and try strafing and backing up with both weapon sets.

## Attack coverage

At contact, the game checks the distance between character centers and the full angle centered on the attacker’s facing. One-handed strikes pick the enemy closest to the aim direction, then the nearer enemy on a tie. A blocked or evaded swing cannot transfer to another target. Two-handed melee swings hit every eligible enemy once.

| Weapon | Reach | Full angle | Targets |
| --- | ---: | ---: | --- |
| Durgan’s hammer | 1.94 m | 90° | One |
| Durgan’s battle axe | 2.25 m | 120° | Multiple |
| Kael’s greatsword | 2.20 m | 120° | Multiple |
| Elyndra’s sword | 1.75 m | 90° | One |
| Nyssara’s daggers | 1.35 m | 90° | One |
| Nyssara’s short swords | 1.62 m | 90° | One |
| Goblin claw | 1.32 m | 60° | One |
| Bow and staff | 14 m | Straight shot | First collision |

Tune the angles in Greyhaven → Rules → Melee. The shield’s guard arc is independent.

## Weapon playtest

Press **Q or LT / L2** to swap without restarting. Watch the upper-left HUD for the equipped weapon. Swapping resets the next swing to the left and preserves health, resources and remaining cooldown. During a committed attack or evade, the swap waits for contact, release or the end of the evade. Press swap again to cancel a queued change.

Try holding attack while walking with each melee weapon. Basic melee swings are free, even at zero Stamina or Mana. Every swing uses the weapon’s base damage and windup. A miss, block, evade or pause beyond the 1.05-second follow-up window resets the next attack to the left.

- Durgan trades his shield for a slower battle axe with more reach and 39 base damage. Holding guard lets half the damage through. A timed block still stops the entire hit and staggers the attacker.
- Kael can roll with his greatsword drawn. Use its 29 damage swings while Stamina regenerates.
- Elyndra’s quick sword deals 16 damage and restores 5 Mana per enemy struck. Blink remains available.

## Nyssara

Press **4** or cycle with Triangle / Y. Nyssara alternates hands on successful hits. Each swing hits one target, even with both blades equipped. The daggers attack faster and the short swords have more reach.

Space or L1 / LB performs a directional Shadow Step. Move or aim toward a clear landing. Test crossing an enemy and stopping at a wall. The upper-left meter shows the 1.6 second cooldown. Automatic targeting behind an enemy and combo-point abilities are future work.

## Kael and Elyndra

Hold **R1 / RB** to plant your feet and display the guide. Aim with the left stick. Press **Square / X** to fire along the indicated line, or hold to repeat. With a mouse, hold the right button to aim at torso height and left-click to fire. Entering fire mode alone never fires a shot.

Kael’s guide is gold and Elyndra’s is blue. A diamond marks the first enemy on the line. The guide stops at walls or 14 metres. Each shot locks its direction when its draw starts. Lead moving targets. Keep holding fire mode through release to shoot, then adjust the next shot. Let go of fire mode to hide the guide, cancel an unfinished shot for free and move again.

A released shot costs its listed amount even on a miss. Red equipment text means you need more Stamina or Mana. Tap L1 / LB or Space to evade. Kael rolls and Elyndra blinks.

- Kael recovers 20 Stamina per second after one second without firing or rolling.
- Elyndra can cross enemies with blink. Walls stop her and an occupied landing shortens the blink. She recovers 2 Mana per second and 1 per staff hit.

Perfect-dodge bonuses and learned spells are outside this first pass.

## Durgan playtest

F5 starts with the 1.40 m skinned Durgan. Press **Z** or click the right stick for a closer view. Movement follows the camera. On a controller, turn the camera with the right stick and face with the left. With a keyboard, use WASD and aim with the mouse. Use left click or Square / X to attack, Space or L1 / LB to guard and Q or L2 / LT to switch weapons.

For the original rigid character, enable **Classic Durgan** on Greyhaven in the Inspector or run `godot --path . -- --classic-durgan`. The original also loads if the new model is unavailable. The classic model still carries its original warhammer.

Durgan V2 and the three other heroes use Blender actions baked into `art/motion/`. Godot plays the checked-in clips without a Blender installation. The fighter still controls movement, collision and hit timing. See [model sources and animation notes](docs/ART-DIRECTION.md#playable-heroes).

1. Equip the hammer and shield and close to within two metres. Tap to swing once or hold to alternate on contact for 24 damage each. The third swing repeats the first slash.
2. Watch the goblin draw its claw back. Step sideways out of its path, or face the attacker and hold block. Durgan carries the shield low on his left side until he guards. Blocking with either weapon set plants your feet immediately. Turn with the left stick or mouse while holding guard. Your back stays vulnerable. A committed swing must reach contact before you can block.
3. Raise your shield in the final 0.18 seconds before impact to stagger the attacker. Look for the blue PERFECT message. Holding early gives a normal BLOCK.
4. Watch the amber meter. Gain 3 Rage per block, 2 when hurt and 10 per kill. Rage decays after ten seconds without combat contact. Spending Rage and learning spells come later.
5. Defeat all three sentinels and use the shrine to continue. For timing practice, select Greyhaven in `tests/fixtures/encounter.tscn`, change Enemy Count to 1 and run again.

## Tuning and checks

Adjust View Height on Greyhaven to change the normal vertical span at the hero. Lower values zoom in. Select Greyhaven to adjust movement, damage, HP, reach, windup, attack intervals, camera tracking, horizontal rotation speed, impact pause and damage numbers. Expand Rules for alternate weapon stats, guard, combo, stagger, Rage, shot cost, shot speed, evasion and resource tuning. Keep windups positive and shorter than half the attack interval. Units are metres and seconds. Select LocalInput for stick dead zones, movement response and controller turning sensitivity.

Run from the checkout with Godot on PATH.

```sh
godot --headless --import
godot --headless --quit-after 10
godot --headless --fixed-fps 60 --script tests/sewers.gd
godot --headless --fixed-fps 60 --script tests/smoke.gd
godot --headless --fixed-fps 60 --script tests/combat.gd
godot --headless --fixed-fps 60 --script tests/feedback.gd
godot --headless --fixed-fps 60 --script tests/durgan.gd
godot --headless --fixed-fps 60 --script tests/ironhand.gd
godot --headless --fixed-fps 60 --script tests/orbit.gd
godot --headless --fixed-fps 60 --script tests/heroes.gd
godot --headless --fixed-fps 60 --script tests/roster.gd
godot --headless --fixed-fps 60 --script tests/stride.gd
godot --headless --fixed-fps 60 --script tests/wrists.gd
godot --headless --fixed-fps 60 --script tests/ranged.gd
godot --headless --fixed-fps 60 --script tests/weapons.gd
godot --headless --fixed-fps 60 --script tests/dungeon.gd
godot --headless --fixed-fps 60 --script tests/sluice.gd
godot --headless --fixed-fps 60 --script tests/art.gd
```

With default tuning expect 44 sewer checks, 10 smoke checks, 18 combat checks, 16 feedback checks, 9 classic model checks, 34 skinned model checks, 33 camera and control checks, 20 hero checks, 53 roster checks, 27 stride checks, 16 wrist checks, 21 ranged checks, 38 weapon checks, 22 dungeon checks, 14 benchmark checks and 14 art checks. Inspect output for engine errors. Manually try both input schemes, strafe while facing an enemy, stop against each wall, rotate the camera left and right and check roof coverage, controller drift and trigger response.

[Game design](docs/Echoes-of-Vaeloth-GDD.md) · [Roadmap](docs/ROADMAP.md) · [Changelog](docs/CHANGELOG.md) · [Art direction](docs/ART-DIRECTION.md) · [Architecture](docs/ARCHITECTURE.md)
