# Echoes of Vaeloth · v0.3

Play Durgan Ironhand in a solo Greyhaven cellar encounter. Defeat three sentinels with a hammer and shield.

![Durgan’s in-engine model, seen in a staged close-up](docs/screenshots/v0.3-durgan.png)

The close-up above uses a portrait camera for inspection. Press **Z** or click the **right stick** during play to switch between two distances at the gameplay angle.

![Godot Compatibility render of Durgan hitting a sentinel during its windup](docs/screenshots/v0.3-combat.png)

This frame comes from a staged hit in the prototype. The red arc shows the next enemy strike. The upper-left panel shows HP, Rage, current weapons and a spell slot that unlocks at level 10 in the planned progression system.

## Launch

Import the root `project.godot` in Godot 4.8 Standard and press **F5**. Alternatively run `godot --path .` after import with a graphical display. The Compatibility renderer draws original procedural models and masonry at runtime. The editor viewport is mostly empty before play.

| Action | Keyboard and mouse | Controller 0 |
| --- | --- | --- |
| Move | WASD | Left stick |
| Face | Point at the floor near the target’s feet | Right stick, or move with right stick neutral |
| Swing | Left click | RT / R2 |
| Block | Space | RB / R1 |
| Toggle close view | Z | Right stick click |
| Restart anytime | R | Start |

## Windows • Watch and Play

This optional launcher automatically runs code from **anyone who can push to main**. Use it only with a trusted repository and a clean playtest checkout. Save your work and close editors using that checkout first. Unsaved editor changes are invisible to Git.

1. In GitHub Desktop, switch to main and pull once to get the launcher. Choose **Repository → Show in Explorer**.
2. Double-click **Watch and Play.cmd** once per playtest session. Select the extracted Godot 4.8 Standard executable if prompted. To skip the chooser, set the Windows user variable `GODOT_EXE` to its full path or put `godot.exe` on PATH.
3. Leave one launcher window open. It fetches main, fast-forwards if needed, imports assets and launches the game. Close the game when done. The watcher then checks immediately and every 30 seconds while idle. It runs each new tip once and leaves an active game alone. Close the launcher window to stop.

The watcher pauses on a different branch, local commits, tracked changes or untracked files. Resolve these yourself or use a separate clean clone. It never stashes, resets or force-pulls. If fetch fails, make sure Git for Windows can run `git fetch origin` in the checkout. Private repositories may need Git Credential Manager sign-in separately from GitHub Desktop. F5 works independently of the launcher.

## First playtest

1. Close to within two metres. Tap to swing once or hold to chain hits for 24, 24 and 31 damage. The third strike pushes survivors away and interrupts their attacks. Move with them to land the next blow.
2. Watch the red arc brighten. Step sideways out of the arc, or face the attacker and hold block. A raised shield leaves your back vulnerable. A committed swing must reach contact before you can block.
3. Raise your shield in the final 0.18 seconds before impact to stagger the attacker. Look for the blue PERFECT message. Holding early gives a normal BLOCK.
4. Watch the amber meter. Gain 3 Rage per block or heavy hit, 2 when hurt and 10 per kill. Rage decays after ten seconds without combat contact. Spending Rage and learning spells come later.
5. Defeat all three sentinels or fall, then restart. For timing practice, select Greyhaven in `main.tscn`, change Enemy Count to 1 and run again.

## Tuning and checks

Select Greyhaven to adjust movement, damage, HP, reach, windup, attack intervals, camera tracking, impact pause and damage numbers. Expand Rules for guard, combo, stagger and Rage tuning. Keep windups positive and shorter than half the attack interval. Units are metres and seconds. Select LocalInput for stick dead zones, movement response and controller turning sensitivity.

Run from the checkout with Godot on PATH.

```sh
godot --headless --import
godot --headless --quit-after 10
godot --headless --fixed-fps 60 --script tests/smoke.gd
godot --headless --fixed-fps 60 --script tests/combat.gd
godot --headless --fixed-fps 60 --script tests/durgan.gd
```

With default tuning expect 10 smoke checks, 16 combat checks and 9 model and camera checks. Inspect output for engine errors. Manually try both input schemes, strafe while facing an enemy, stop against each wall, verify the camera follows without rotating and check controller drift and trigger response.

[Game design](docs/Echoes-of-Vaeloth-GDD.md) · [Roadmap](docs/ROADMAP.md) · [Changelog](docs/CHANGELOG.md) · [Art direction](docs/ART-DIRECTION.md) · [Architecture](docs/ARCHITECTURE.md)
