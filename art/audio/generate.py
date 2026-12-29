"""Rebuild the original combat Foley. Requires NumPy and SciPy, offline only."""
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, sosfilt

RATE = 44100
rng = np.random.default_rng(42)
t = np.arange(RATE) / RATE
tau = 2 * np.pi


def noise(lo, hi):
    band = butter(2, (lo, hi), btype="bandpass", fs=RATE, output="sos")
    samples = sosfilt(band, rng.normal(size=RATE))
    return samples / samples.std()


def decay(seconds, rise=.002):
    return (1 - np.exp(-t / rise)) * np.exp(-t / seconds)


def ring(notes, length):
    return sum(np.sin(tau * hz * t) * decay(length / (1 + i * .24)) / (1 + .4 * i)
               for i, hz in enumerate(notes))


def save(name, samples, length, peak):
    # Two short, diffuse reflections from the stone walls.
    wet = samples.copy()
    for delay, gain in [(.031, .14), (.054, .09)]:
        wet += gain * np.roll(samples, int(delay * RATE))
    wet = wet[:int(length * RATE)]
    wet[-880:] *= np.linspace(1, 0, 880)
    pcm = (wet * (peak * 32767 / np.max(np.abs(wet)))).astype("<i2")
    with wave.open(str(Path(__file__).with_name(name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "NONE"))
        stream.writeframes(pcm.tobytes())


crack = noise(780, 7200) * decay(.014, .0005)
thump = np.sin(tau * (67*t - 2*np.exp(-78*t))) * decay(.068)
grit = noise(130, 680) * decay(.042)
save("step", .8*grit + .32*crack + np.roll(noise(700, 3300)*decay(.035), 1700), .25, .16)
save("swing", (noise(90, 370) + .42*noise(450, 1600)) * np.exp(-((t-.085)/.044)**2), .26, .23)
save("hit", thump + .8*crack + .68*grit + .22*ring([427, 932, 1640], .052), .36, .51)
save("heavy", 1.65*thump + crack + grit + .5*ring([229, 361, 785, 1491], .112)
     + .22*noise(65, 150)*decay(.13), .65, .71)
save("clash", crack + .55*grit + .55*ring([636, 1031, 1689, 2263, 3807], .158), .73, .49)
save("bow", .46*crack + ring([172, 344, 517, 695], .053) + .29*noise(900, 2500)*decay(.05), .32, .3)
save("arrow", .65*grit + crack + .55*ring([318, 769], .038), .24, .38)
save("cast", np.sin(tau*(285*t+1190*t*t))*decay(.083,.012) + .35*noise(700, 3400)*decay(.07), .39, .24)
save("arcane", thump + .63*crack + .56*ring([784, 1175, 1568, 1976], .155)
     + .32*noise(1200, 5200)*decay(.085), .77, .44)
