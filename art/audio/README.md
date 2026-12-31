# Combat sounds

## Recorded footsteps

The six `stone_*.wav` files are Fantozzi’s [Footsteps (Grass/Sand & Stone)](https://opengameart.org/content/fantozzis-footsteps-grasssand-stone), distributed under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) in the [FPS Asset Kit](https://github.com/petroulacl/fps-asset-kit/tree/a19b7458a593598211c95ec46ef4eb4b6d1f94d7/sfx/footsteps/Fantozzi-footsteps/flac). Each foot has three stone takes. Godot selects the matching side at landing and plays the recording at its original pitch.

To reproduce the conversion, run this from the source FLAC folder and copy the resulting WAVs here.

```sh
for take in L1 L2 L3 R1 R2 R3; do
    ffmpeg -i "Fantozzi-Stone$take.flac" -ac 1 -af volume=-19dB "stone_$take.wav"
done
```

## Original combat effects

The remaining 24 mono WAVs were synthesized for Echoes of Vaeloth and are released under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Weapon sounds layer moving air, damped impacts and short metal resonances. Spells share a low, breathy resonance.

Godot imports the WAVs directly. To regenerate the eight synthesized cues offline, run `python art/audio/generate.py` with NumPy and SciPy installed, then `godot --headless --import`. This leaves the recorded footsteps alone. Tune overall playback with **Feedback → Sound Level** in `main.tscn`.
