# Combat sounds

These 27 original mono WAVs were synthesized for Echoes of Vaeloth and are released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). They use no third-party recordings or sample libraries.

Each of the nine cues has three takes. Godot picks a different take on each consecutive play of a cue. Footsteps combine heel, toe and grit. Weapon sounds layer moving air, damped impacts and short metal resonances. Spells share a low, breathy resonance. All use the same short stone-room response.

Godot imports the WAVs directly. To regenerate them offline, run `python art/audio/generate.py` with NumPy and SciPy installed, then `godot --headless --import`. The table in the generator sets the duration and initial 200 ms RMS target in dBFS for each cue before soft limiting. Tune overall playback with **Feedback → Sound Level** in `main.tscn`.
