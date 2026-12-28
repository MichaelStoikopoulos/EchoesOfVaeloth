# Echoes of Vaeloth

Play Durgan Ironhand in a solo Greyhaven cellar encounter. Defeat the sentinel with your hammer. The [game design document](docs/Echoes-of-Vaeloth-GDD.md) describes the longer-term cooperative RPG.

## Launch

Import the root `project.godot` in Godot 4.8 Standard and press **F5**. Alternatively run `godot --path .` from the checkout with a graphical display. The Compatibility renderer draws original procedural models and masonry at runtime. The editor viewport is mostly empty before play.

| Action | Keyboard and mouse | Controller 0 |
| --- | --- | --- |
| Move | WASD | Left stick |
| Face | Point at the floor near the target's feet | Right stick, or move with right stick neutral |
| Swing | Left click | RT / R2 |
| Restart anytime | R | Start |

Hold attack to repeat. Face the sentinel and close to within two metres. Each hit removes a quarter of its health at default settings. Step away during its backswing to avoid damage. Watch Durgan's health at top left.

## Development

Select Greyhaven in `main.tscn` to tune each fighter's health, speed, damage, reach, interval and windup. Use positive values and keep windup shorter than half the interval. Distances use metres and timers use seconds.

The session owns three possible party slots and starts one. Each source supplies movement, aim and attack to a shared fighter simulation. Additional local devices, network transport and replication remain future work.

## Checks

From the repository root with Godot on PATH run

```sh
godot --headless --import
godot --headless --quit-after 10
godot --headless --fixed-fps 60 --script tests/smoke.gd
```

Check for script errors and ten PASS lines from the smoke test. It exercises pursuit, damage, misses, kills, wall collision, defeat, restart and party HUD layout. For a manual pass, strafe while facing the enemy, walk into each wall, verify the camera follows without rotating, clear the room and restart. Repeat with a controller and check stick drift and trigger response.
