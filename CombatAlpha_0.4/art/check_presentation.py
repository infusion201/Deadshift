"""Check the release payload with the Python standard library (Studio checked separately)."""
from pathlib import Path
import math
import re
import struct
import wave

art=Path(__file__).resolve().parent
config=(art.parent/"AudioConfig.lua").read_text().partition("Aliases")[0]
cues=set(re.findall(r'(\w+) = \{ Channel = "',config))
wavs=list((art/"sound").glob("*.wav"))
assert cues=={p.stem for p in wavs} and len(cues)==32
for path in wavs:
    with wave.open(str(path)) as w:
        assert (w.getnchannels(),w.getsampwidth(),w.getframerate())==(1,2,32000)
        samples=[s[0] for s in struct.iter_unpack("<h",w.readframes(w.getnframes()))]
        assert 0<max(map(abs,samples))<32767 and len(samples)<=4*32000,path
textures=list((art/"finishes").glob("*_rough.png"))
assert len(textures)==10
for rough in textures:
    for path in (rough,rough.with_name(rough.name.replace("_rough",""))):
        raw=path.read_bytes()
        assert raw[:8]==b"\x89PNG\r\n\x1a\n" and struct.unpack(">II",raw[16:24])==(512,512)
for bank,count in [("CrownTake",50),("HandlingTakes",225)]:
    data=(art.parent/(bank+".lua")).read_text()
    frames=re.findall(r'CFrame.new\(([^)]*)\)',data)
    assert len(frames)==count
    for frame in frames:
        values=list(map(float,frame.split(",")))
        assert len(values)==12 and all(map(math.isfinite,values))
        axes=[values[i:i+3] for i in (3,6,9)]
        for i,a in enumerate(axes):
            for j,b in enumerate(axes):
                assert abs(sum(x*y for x,y in zip(a,b))-int(i==j))<.0001
for path in [art/"CrownFlourish.fbx",*(art/"body").glob("*.fbx"),*(art/"handling").glob("*.fbx")]:
    assert path.read_bytes().startswith(b"Kaydara FBX Binary"),path
for path in [art/"CrownFlourish.mp4",art/"body/Uppercut.mp4",art/"handling/EmptyReload.mp4"]:
    raw=path.read_bytes()
    assert raw[4:8]==b"ftyp" and b"moov" in raw and b"mdat" in raw,path
print("Verified 32 PCM cues, ten paired texture maps, 275 rigid grip/weapon samples and three motion previews")
