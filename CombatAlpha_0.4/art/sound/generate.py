"""Render original, sample-free DEADSHIFT Foley and energy transients."""
from pathlib import Path
import wave
import zlib
import numpy as np

ROOT = Path(__file__).resolve().parent
RATE = 32000


def render(name, seconds, layers):
    rng = np.random.default_rng(zlib.crc32(name.encode()))
    t = np.arange(round(seconds * RATE)) / RATE
    signal = np.zeros_like(t)
    for delay, frequency, sweep, decay, noise, gain in layers:
        x = np.maximum(0, t - delay)
        phase = 2 * np.pi * (frequency * x + sweep * .04 * (1 - np.exp(-x / .04)))
        grit = rng.uniform(-1, 1, len(t))
        grain = np.convolve(grit, np.ones(7) / 3, mode="same")
        wavelet = np.sin(phase) + .17 * np.sin(phase * 2.04)
        signal += gain * (wavelet * (1-noise) + grain * noise) * np.exp(-x/decay) * np.minimum(x/.002, 1)
    signal *= np.minimum((seconds-t)/.025, 1)
    pcm = np.int16(22000 * signal / max(1, np.max(np.abs(signal))))
    with wave.open(str(ROOT / (name + ".wav")), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        file.writeframes(pcm.astype("<i2").tobytes())


for i, name in enumerate(("Wasp", "Raptor", "Breach", "Atlas", "Longshot", "Falcon")):
    bass = (135, 98, 68, 74, 52, 104)[i]
    render(name, .5, [(0, bass, 460, .048+i*.004, .46, 1), (.007, 850, 1500, .019, .83, .8),
                      (.047+i*.006, 320, 120, .015, .56, .35), (.1, bass, 60, .08, .7, .15)])
for i, name in enumerate(("Vector", "Voltage", "Rupture", "Singularity", "Sever", "Inferno", "Glitch", "Resonance")):
    pitch = (118, 740, 64, 86, 680, 102, 475, 192)[i]
    render(name, .75, [(0, pitch, pitch*1.8, .14, (.1,.4,.8,.08,.45,.75,.3,.04)[i], .85),
                       (.06, pitch*1.51, -pitch*.7, .13, .18, .5), (.15, pitch*.75, pitch, .14, .12, .3)])
for name, freq, decay, fuzz, repeats in (
    ("Reload", 680,.018,.72,(0,.09,.34)), ("Equip", 360,.026,.7,(0,.075)),
    ("Slash", 440,.065,.94,(0,.028)), ("Punch", 95,.052,.48,(0,)),
    ("Kick", 68,.067,.5,(0,.025)), ("Block", 360,.048,.5,(0,.016)),
    ("PerfectBlock", 720,.09,.24,(0,.045)), ("GuardBreak", 90,.1,.72,(0,.08)),
    ("Dash", 185,.12,.82,(0,)), ("Slide", 110,.14,.96,(0,.07)),
    ("Wall", 190,.05,.83,(0,.12)), ("DashReady", 580,.045,.06,(0,)),
    ("Streak", 230,.09,.12,(0,.08)), ("Elimination", 295,.07,.42,(0,.055)),
    ("Menu", 590,.022,.12,(0,)), ("Extinction", 36,.43,.51,(0,.07,.19)),
):
    render(name, max(repeats) + decay*6, [(d, freq*(1+i*.12), freq*2, decay, fuzz, 1/(1+i*.35))
                                           for i,d in enumerate(repeats)])
# Periodic industrial ventilation loop. Integer cycle counts and periodic noise
# interpolation keep the loop seam continuous. This is machinery ambience.
t=np.arange(RATE*4)/RATE
rng=np.random.default_rng(193)
knots=rng.normal(0,.12,800)
air=np.interp(t,np.linspace(0,4,801),np.r_[knots,knots[0]])
rotor=np.sin(2*np.pi*48*t+.18*np.sin(2*np.pi*3*t))
pcm=np.int16(5200*(rotor*.42+air+.09*np.sin(2*np.pi*144*t)))
with wave.open(str(ROOT/"LobbyVent.wav"),"wb") as file:
    file.setparams((1,2,RATE,0,"NONE","not compressed"))
    file.writeframes(pcm.astype("<i2").tobytes())
render("RoundStart", .64, [(0,155,420,.11,.28,.8),(.19,310,-120,.13,.16,.65)])
