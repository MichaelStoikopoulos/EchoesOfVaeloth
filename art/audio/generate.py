"""Rebuild the original combat Foley offline with NumPy and SciPy."""
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

RATE = 44100
T = np.arange(RATE) / RATE
RNG = np.random.default_rng(721)


def band(samples, low, high):
    filt = butter(3, (low, high), btype="bandpass", fs=RATE, output="sos")
    return sosfilt(filt, samples)


def envelope(at, rise, decay):
    age = np.maximum(T - at, 0)
    return -np.expm1(-age / rise) * np.exp(-age / decay)


def layer(low, high, decay, rise=.003, at=0):
    """A fresh band of friction, air or body resonance per contact."""
    noise = band(RNG.normal(size=RATE), low, high)
    return noise / noise.std() * envelope(at, rise, decay)


def metal(decay, at=0):
    # Slightly detuned, inharmonic modes decay faster at the top of the band.
    modes = [351, 584, 935, 1376, 2158, 2991, 3960]
    return sum(np.sin(2*np.pi*hz*RNG.uniform(.97, 1.03)*T) *
               envelope(at, .003, decay/(1 + .21*i)) / (1 + .32*i)
               for i, hz in enumerate(modes))


def scuff(at, duration, count):
    # Short, uneven grains of grit moving under leather or steel.
    return sum(layer(470, RNG.uniform(1500, 3600), RNG.uniform(.005, .019),
                     .0018, at + RNG.uniform(0, duration)) * RNG.uniform(.12, .42)
               for _ in range(count))


def swing():
    # The leading edge moves air first, then the cloth and weapon tail pass.
    peak = RNG.uniform(.059, .081)
    return (layer(78, 315, .20, .018) * np.exp(-((T-peak)/.054)**2) +
            .49*layer(330, 1100, .18, .023)*np.exp(-((T-peak-.016)/.036)**2) +
            .13*layer(850, 2300, .054, .009, peak) + .13*scuff(.012, .07, 4))


def impact(heavy):
    body = layer(53 if heavy else 76, 158 if heavy else 210, .083 if heavy else .047)
    return (body + .68*layer(210, 490, .024, .002) +
            .38*layer(620, 2500, .014, .0015) + .26*scuff(.004, .037, 6) +
            .12*metal(.065) + (.44*layer(78, 275, .052, .006, .043) +
                               .24*scuff(.06, .105, 8) if heavy else 0))


def clash():
    return (layer(91, 278, .051) + .57*layer(490, 2600, .029, .0018) +
            .34*metal(.135) + .21*metal(.074, .013) + .21*scuff(.008, .053, 6))


def bow():
    return (layer(136, 302, .028) + .55*layer(370, 810, .041, .002) +
            .34*layer(1050, 3100, .018, .0016) +
            .34*layer(160, 470, .036, .005, .018) + .26*layer(540, 1800, .064, .022))


def arrow():
    return (layer(104, 243, .036) + .64*layer(390, 870, .019, .0018) +
            .46*layer(950, 2900, .012, .0015) + .36*scuff(.008, .053, 6) +
            .19*layer(265, 380, .046, .003, .026))


def cast():
    return (layer(105, 218, .165, .042) + .47*layer(310, 610, .127, .029) +
            .25*layer(800, 2150, .129, .038) + .24*layer(191, 201, .16, .04, .052))


def arcane():
    return (layer(51, 135, .106, .006) + .57*layer(214, 446, .058) +
            .32*layer(530, 1850, .047) + .21*scuff(.015, .096, 9) +
            .22*layer(188, 205, .18, .027) + .13*layer(425, 463, .13, .036))


# A common dark, diffuse stone room. Linear convolution keeps the tail
# from wrapping into the attack. Leave space between consecutive footsteps.
room = layer(120, 2450, .078, .006, .016)[:int(.42*RATE)]
room *= .19 / np.linalg.norm(room)
room[0] = 1


def save(name, samples, length, level_db):
    wet = fftconvolve(band(samples, 43, 5200), room)[:int(length*RATE)]
    wet[-2205:] *= np.cos(np.linspace(0, np.pi/2, 2205))**2
    # Match the energy of successive takes, with a soft ceiling for transients.
    rms = np.mean(wet[:int(.2*RATE)]**2)**.5
    wet = .53*np.tanh(wet * 10**(level_db/20) / (.53*rms))
    pcm = np.rint(wet*32767).astype("<i2")
    with wave.open(str(Path(__file__).with_name(name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "NONE"))
        stream.writeframes(pcm.tobytes())


if __name__ == "__main__":
    # Resume the original PCG64 sequence after the retired synthesized steps.
    # This keeps the other eight cues byte-identical to their shipped takes.
    state = RNG.bit_generator.state
    state["state"]["state"] = 194091538342670477974704501104506734736
    RNG.bit_generator.state = state
    for cue, build, duration, level in [
        ("swing", swing, .39, -30),
        ("hit", lambda: impact(False), .46, -26),
        ("heavy", lambda: impact(True), .66, -23), ("clash", clash, .68, -27),
        ("bow", bow, .39, -30), ("arrow", arrow, .42, -28),
        ("cast", cast, .74, -30), ("arcane", arcane, .86, -25),
    ]:
        for suffix in ["", "_2", "_3"]:
            save(cue + suffix, build(), duration, level)
