"""Verify exported GLB buffers and their correspondence to the Studio mesh index."""

import json
import math
import re
import struct
from pathlib import Path

root = Path(__file__).resolve().parent
index = (root.parent / "MeshIndex.lua").read_text()
expected, anchors = {}, {}
for line in index.splitlines():
    if line.endswith("Meshes={"):
        label = line.split("=")[0]
        for key, coords in re.findall(r"(\w+)=\{([\d.,-]+)\}", line):
            anchors[label + "_" + key] = tuple(map(float, coords.split(",")))
    if line.startswith('{"'):
        role, material, pos, size = json.loads(line.rstrip(",").replace("{", "[").replace("}", "]"))
        expected[f"{label}_{role}_{material}"] = (pos, size)


def close(a, b):
    assert len(a) == len(b) and max(abs(x - y) for x, y in zip(a, b)) < 1e-5, (a, b)


def read(doc, buf, i):
    a = doc["accessors"][i]
    view = doc["bufferViews"][a["bufferView"]]
    kind = {5126: "f", 5123: "H", 5125: "I", 5121: "B"}[a["componentType"]]
    entry = struct.Struct("<" + kind * {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]])
    offset = view.get("byteOffset", 0) + a.get("byteOffset", 0)
    return [
        entry.unpack_from(buf, offset + j * view.get("byteStride", entry.size))
        for j in range(a["count"])
    ]


paths = list((root / "models").glob("*.glb"))
assert len(paths) == 18
mesh_count, triangle_count = 0, 0
for path in paths:
    raw = path.read_bytes()
    magic, version, total, length, tag = struct.unpack_from("<4sIII4s", raw)
    assert (magic, version, total, tag) == (b"glTF", 2, len(raw), b"JSON")
    doc = json.loads(raw[20 : 20 + length])
    size, tag = struct.unpack_from("<I4s", raw, 20 + length)
    buf = raw[28 + length :]
    assert tag == b"BIN\x00" and size == len(buf)
    for node in doc["nodes"]:
        name = node["name"]
        assert name.startswith(path.stem) and "rotation" not in node and "scale" not in node
        side = name.split("_")[0][len(path.stem) :]
        offset = {"L": -0.45, "R": 0.45, "": 0}[side]
        origin = node.get("translation", [0, 0, 0])
        if "mesh" not in node:
            close([origin[0] - offset, *origin[1:]], anchors.pop(name))
            continue
        close(origin, (offset, 0, 0))
        pos, dims = expected.pop(name)
        mesh = doc["meshes"][node["mesh"]]
        assert len(mesh["primitives"]) == 1
        prim = mesh["primitives"][0]
        assert prim.get("mode", 4) == 4
        points = read(doc, buf, prim["attributes"]["POSITION"])
        normals = read(doc, buf, prim["attributes"]["NORMAL"])
        uvs=read(doc,buf,prim["attributes"]["TEXCOORD_0"])
        assert len(uvs)==len(points) and all(math.isfinite(x) for uv in uvs for x in uv)
        assert len(points) == len(normals) and all(0.99 < math.hypot(*n) < 1.01 for n in normals)
        assert all(math.isfinite(x) for p in points for x in p)
        extents = list(zip(*points))
        close(pos, [(min(a) + max(a)) / 2 for a in extents])
        close(dims, [max(a) - min(a) for a in extents])
        ids = [row[0] for row in read(doc, buf, prim["indices"])]
        assert 0 < len(ids) < 30000 and len(ids) % 3 == 0 and max(ids) < len(points)
        for j in range(0, len(ids), 3):
            assert len(set(ids[j : j + 3])) == 3
        mesh_count += 1
        triangle_count += len(ids) // 3
assert not expected and not anchors
print(
    f"Verified {len(paths)} GLBs, {mesh_count} named meshes, {triangle_count} triangles, all anchors and bounds"
)
