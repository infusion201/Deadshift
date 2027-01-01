"""blender --background --factory-startup --python-exit-code 1 --python art/build.py"""

import itertools
import math
import sys
from collections import defaultdict
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

OUT = Path(__file__).resolve().parent
EXPORT = OUT / "models"
EXPORT.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
bpy.context.preferences.filepaths.save_version = 0
PI = math.pi
palette = {
    "Ink": "141c2e",
    "Graphite": "344361",
    "Alloy": "8295b2",
    "Shell": "dae5f3",
    "Ice": "b8e6ff",
    "Pulse": "16e2f5",
    "Brass": "ffc359",
    "Flame": "ff5533",
    "Viridian": "47ffbe",
    "Orchid": "bd73ff",
    "Rose": "ff5790",
    "Black": "161127",
    "White": "fff8e4",
    "Cloth": "232337",
}
mats = {}
for key, code in palette.items():
    rgba = [int(code[i : i + 2], 16) / 255 for i in (0, 2, 4)] + [1]
    mat = bpy.data.materials.new(key)
    mat.diffuse_color = [v**2.2 for v in rgba]
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = mat.diffuse_color
    bsdf.inputs["Metallic"].default_value = 0.73 if key in ("Alloy", "Brass", "Ice", "Black") else 0.23
    bsdf.inputs["Roughness"].default_value = 0.29 if key != "Cloth" else 0.68
    if key in ("Pulse", "Flame", "Viridian", "Orchid", "Rose"):
        bsdf.inputs["Emission Color"].default_value = mat.diffuse_color
        bsdf.inputs["Emission Strength"].default_value = 1.6
    mats[key] = mat


texture=bpy.data.images.new("GripRoughness",width=128,height=128)
pixels=[]
for y in range(128):
    for x in range(128):
        value=0.58+0.12*math.sin(x*1.7)*math.sin(y*1.7)+0.07*math.sin((x+y)*0.33)
        pixels.extend((value,value,value,1))
texture.pixels=pixels
texture.filepath_raw=str(OUT / "grip_roughness.png")
texture.file_format="PNG"
texture.save()
texture.pack()
# Coordinates in studs, +Y forward, +Z up. Every independent detail is closed.
# Batch by movable group and finish to keep the number of MeshParts small.
def solid(role, mat, verts, faces, edge=0):
    bm = bmesh.new()
    vs = [bm.verts.new(v) for v in verts]
    for face in faces:
        bm.faces.new([vs[i] for i in face])
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    if edge:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=edge, segments=3 if asset_is_knife else 1, clamp_overlap=True)
    bmesh.ops.triangulate(bm, faces=list(bm.faces))
    bm.normal_update()
    assert all(e.is_manifold for e in bm.edges)
    assert all(f.calc_area() > 1e-10 for f in bm.faces), (role, mat)
    assert bm.calc_volume(signed=True) > 0
    pts, tris = batches[role, mat]
    start = len(pts)
    bm.verts.index_update()
    pts.extend(tuple(v.co) for v in bm.verts)
    tris.extend(tuple(start + v.index for v in f.verts) for f in bm.faces)
    bm.free()


def panel(role, mat, width, yz, x=0, edge=0.008):
    n = len(yz)
    sides = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
    solid(
        role,
        mat,
        [(x + s * width / 2, y, z) for s in (-1, 1) for y, z in yz],
        [range(n), range(n, 2 * n)] + sides,
        edge,
    )


def box(role, mat, w, y, z, length, h, x=0, edge=0.012, rake=0):
    a, b, c, d = y - length / 2, y + length / 2, z - h / 2, z + h / 2
    panel(
        role,
        mat,
        w,
        [(a, c), (b, c), (b + rake, d), (a + rake, d)],
        x,
        min(edge, w / 4, h / 4, length / 4),
    )


def hoop(role, mat, y, z, r, depth, bore=0, lateral=False, x=0, n=12):
    # Polygonal lenses and rings with a genuine open centre.
    pts, faces = [], []
    for radius in [r, bore] if bore else [r]:
        for side in (-1, 1):
            for i in range(n):
                a = (i + 0.5) * 2 * PI / n
                u, v, w = math.cos(a) * radius, side * depth / 2, math.sin(a) * radius
                pts.append((x + (v if lateral else u), y + (u if lateral else v), z + w))
        base = len(pts) - 2 * n
        for i in range(n):
            a, b = base + i, base + (i + 1) % n
            faces.append((a, b, b + n, a + n))
    if bore:
        for offset in (0, n):
            for i in range(n):
                a, b = offset + i, offset + (i + 1) % n
                faces.append((a, b, b + 2 * n, a + 2 * n))
    else:
        faces.extend([range(n), range(n, 2 * n)])
    solid(role, mat, pts, faces)


# Each profile gets its own proportions, side cut line, vents and light signature.
guns = {
    "Wasp": ("SMG", 0.98, 0.42, 0.35, 0.52, "Brass"),
    "Raptor": ("AR", 1.40, 0.73, 0.54, 0.67, "Pulse"),
    "Breach": ("Shotgun", 1.52, 0.78, 0.38, 0.51, "Flame"),
    "Atlas": ("LMG", 1.66, 0.83, 0.56, 0.89, "Viridian"),
    "Longshot": ("Sniper", 1.55, 0.98, 1.17, 0.51, "Orchid"),
    "Falcon": ("DMR", 1.42, 0.88, 0.87, 0.61, "Rose"),
}


def gun(name):
    cls, nose, tail, tube, depth, accent = guns[name]
    heavy = cls == "LMG"
    w = 0.46 if heavy else 0.36 if cls == "Shotgun" else 0.31
    half = w / 2
    box("Body", "Ink", w, (nose - 0.33) / 2, 0.34, nose + 0.33, 0.37, edge=0.042)
    box("Body", "Graphite", w + 0.015, 0.2, 0.19, 0.89, 0.20, edge=0.025)
    panel(
        "Body",
        "Shell",
        w + 0.045,
        [
            (-0.31, 0.31),
            (-0.13, 0.22),
            (0.36, 0.22),
            (0.58, 0.42),
            (0.79, 0.42),
            (0.88, 0.54),
            (-0.19, 0.54),
            (-0.31, 0.45),
        ],
    )
    panel(
        "Shroud",
        "Shell",
        w + 0.02,
        [
            (0.71, 0.2),
            (nose - 0.09, 0.2),
            (nose, 0.31),
            (nose, 0.52),
            (0.94, 0.52),
            (0.73, 0.37),
            (0.61, 0.37),
        ],
    )
    for s in (-1, 1):
        x = s * (half + 0.026)
        box("Body", "Ink", 0.016, 0.078, 0.385, 0.51, 0.108, x, rake=0.068)
        box("Body", accent, 0.018, 0.13, 0.388, 0.31, 0.03, x + s * 0.009, rake=0.018)
        hoop("Body", "Alloy", -0.18, 0.355, 0.044, 0.024, 0.019, True, x, 8)
        for j in range(max(1, int((nose - 0.8) * 8))):
            box(
                "Shroud",
                "Ink",
                0.018,
                0.79 + j * 0.115,
                0.325,
                0.053,
                0.154,
                s * (half + 0.011),
                rake=0.085,
            )
        box("Shroud", accent, 0.018, nose - 0.09, 0.398, 0.036, 0.177, s * (half + 0.012))
    # Recessed serial plate with a split chevron on the receiver cheek.
    for side in (-1,1):
        panel("Body","Graphite",.012,[(.10,.28),(.39,.28),(.46,.34),(.16,.34)],x=side*(half+.012),edge=.002)
        for offset in (0,.08):
            panel("Body","Alloy",.009,[(.18+offset,.295),(.20+offset,.295),(.24+offset,.328),(.22+offset,.328)],x=side*(half+.022),edge=.001)
    box("Body", "Ink", 0.22, 0.23, 0.55, 1.02, 0.045)
    for i in range(8):
        box("Body", "Alloy", 0.246, -0.21 + i * 0.119, 0.584, 0.082, 0.032, edge=0.005)
    box("Grip", "Ink", 0.19, -0.112, -0.093, 0.239, 0.506, rake=0.139, edge=0.035)
    box("Grip", "Graphite", 0.204, -0.088, -0.1, 0.155, 0.31, rake=0.087, edge=0.02)
    for i in range(4):
        box("Grip", "Ink", 0.21, -0.076 + 0.019 * i, -0.213 + 0.063 * i, 0.132, 0.027, rake=0.009)
    panel(
        "Stock",
        "Graphite",
        w * 0.72,
        [
            (-tail - 0.33, 0.023),
            (-tail - 0.20, 0.023),
            (-tail + 0.01, 0.21),
            (-0.23, 0.25),
            (-0.23, 0.43),
            (-tail - 0.24, 0.43),
            (-tail - 0.33, 0.32),
        ],
    )
    box("Stock", "Ink", w * 0.86, -tail - 0.31, 0.227, 0.097, 0.505)
    box("Stock", "Shell", w * 0.86, -tail * 0.5 - 0.31, 0.435, tail * 0.76, 0.11, rake=0.065)
    box("Stock", accent, w * 0.89, -tail - 0.225, 0.256, 0.042, 0.26)
    if cls in ("DMR", "Sniper"):
        box("Stock", "Black", 0.22, -tail * 0.5 - 0.29, 0.516, tail * 0.5, 0.08, rake=0.048)
        box("Body", "Alloy", w + 0.08, 0.32, 0.278, 0.31, 0.054)
    mw = 0.535 if heavy else 0.219
    rake = -0.122 if cls in ("AR", "SMG") else 0.025
    ml = 0.55 if heavy else 0.32
    box("Magazine", "Graphite", mw, 0.45, 0.18 - depth / 2, ml, depth, rake=rake, edge=0.038)
    box("Magazine", "Ink", mw + 0.039, 0.45, 0.19 - depth, ml + 0.027, 0.087)
    for i in range(3):
        box(
            "Magazine",
            "Alloy",
            mw + 0.012,
            0.33 + i * 0.072,
            0.103 - depth / 2,
            0.021,
            depth * 0.57,
            rake=rake * 0.57,
        )
    box("Magazine", accent, mw + 0.019, 0.45, 0.265 - depth, ml * 0.83, 0.028)
    hoop("Barrel", "Alloy", nose + tube * 0.5, 0.35, 0.094, tube + 0.08)
    if cls == "Shotgun":
        hoop("Barrel", "Graphite", nose + tube * 0.4, 0.168, 0.087, tube * 0.9)
        box("Underbarrel", "Ink", 0.365, 1.124, 0.128, 0.63, 0.2)
        for i in range(6):
            box("Underbarrel", "Graphite", 0.389, 0.88 + i * 0.095, 0.133, 0.046, 0.209)
    else:
        box("Underbarrel", "Graphite", w * 0.9, nose - 0.206, 0.142, 0.285, 0.145, rake=0.038)
    if heavy:
        box("Body", "Graphite", 0.5, 0.425, 0.59, 0.55, 0.134)
        for i in range(5):
            hoop("Barrel", "Ink", nose + i * 0.078, 0.35, 0.135, 0.04)
    # Class-specific outlines and relief badges.
    if cls == "Shotgun":
        panel("Body", "Graphite", 0.44, [(-0.32, 0.44), (0.44, 0.45), (0.31, 0.57), (-0.25, 0.57)])
        for i in range(4):
            box("Body", accent, 0.412, -0.131 + i * 0.12, 0.303, 0.052, 0.178, rake=0.05)
    elif cls == "SMG":
        panel("Stock", "Ink", 0.24, [(-0.64, 0.01), (-0.07, 0.144), (-0.13, 0.245), (-0.69, 0.219)])
        box("Stock", accent, 0.255, -0.496, 0.133, 0.17, 0.03, rake=0.04)
    elif cls == "LMG":
        panel("Body", "Ink", 0.54, [(0.25, 0.53), (0.58, 0.814), (1.23, 0.814), (1.348, 0.56)])
        panel("Body", "Shell", 0.564, [(0.36, 0.57), (0.603, 0.783), (1.19, 0.783), (1.28, 0.57)])
        box("Body", "Graphite", 0.577, 0.733, 0.664, 0.459, 0.098, rake=0.082)
        for i in range(3):
            box("Body", accent, 0.591, 0.62 + i * 0.093, 0.662, 0.042, 0.067, rake=0.046)
        box("Magazine", "Ink", 0.575, 0.417, -0.18, 0.418, 0.297, edge=0.043)
        box("Magazine", accent, 0.581, 0.418, -0.125, 0.289, 0.04, rake=0.043)
    elif cls == "Sniper":
        panel(
            "Shroud",
            "Graphite",
            0.369,
            [
                (0.23, 0.214),
                (0.743, 0.056),
                (1.63, 0.056),
                (1.849, 0.376),
                (1.78, 0.526),
                (1.58, 0.51),
                (1.47, 0.176),
            ],
        )
        box("Shroud", "Shell", 0.38, 1.136, 0.104, 0.77, 0.083, rake=0.06)
        for i in range(5):
            hoop("Barrel", "Ink", 1.89 + i * 0.084, 0.35, 0.119, 0.033)
        for i in range(3):
            box("Shroud", accent, 0.39, 1.076 + i * 0.082, 0.102, 0.036, 0.081, rake=0.044)
    elif cls == "DMR":
        panel(
            "Stock",
            "Ink",
            0.234,
            [(-1.143, 0.09), (-0.364, -0.21), (-0.173, -0.296), (-0.168, -0.17), (-1.115, 0.22)],
        )
        box("Stock", accent, 0.245, -0.849, 0.066, 0.184, 0.032, rake=-0.07)
        for i in range(3):
            box("Body", "Alloy", 0.38, -0.116 + i * 0.066, 0.282, 0.033, 0.083, rake=0.04)
    else:
        box("Underbarrel", "Graphite", 0.188, 0.925, -0.054, 0.192, 0.386, rake=0.111)
        box("Underbarrel", accent, 0.193, 0.94, -0.141, 0.145, 0.045, rake=0.014)
        for i in range(3):
            box("Stock", "Alloy", 0.205, -0.839 + i * 0.161, 0.093, 0.061, 0.25, rake=0.09)
    hoop("Muzzle", "Ink", nose + tube, 0.35, 0.131, 0.21, 0.061)
    hoop("Muzzle", accent, nose + tube + 0.066, 0.35, 0.134, 0.025, 0.06)
    box("Optic", "Ink", 0.212, 0.123, 0.621, 0.25, 0.066)
    scope = cls in ("Sniper", "DMR")
    length = 1.02 if cls == "Sniper" else 0.694 if scope else 0.167
    hoop("Optic", "Graphite", 0.123, 0.797, 0.191, length, 0.142, n=16 if scope else 8)
    for d in (-1, 1):
        hoop(
            "Optic", accent, 0.123 + d * length * 0.49, 0.797, 0.196, 0.027, 0.146, n=16 if scope else 8
        )
        if scope:
            hoop("Optic", "Ink", 0.123 + d * length * 0.58, 0.797, 0.219, 0.14, 0.144, n=16)
    if scope:
        hoop("Optic", "Alloy", 0.123, 0.95, 0.072, 0.426, 0, True)
    if heavy:
        for (role, _), (points, _) in batches.items():
            if role == "Optic":
                points[:] = [(x, y - 0.245, z) for x, y, z in points]
    box("Module", "Ink", 0.115, nose - 0.21, 0.385, 0.34, 0.11, half + 0.065)
    box("Module", accent, 0.12, nose - 0.045, 0.385, 0.034, 0.094, half + 0.065)
    return {
        "RightGrip": (0, 0, 0),
        "LeftGrip": (0, 0.987, -0.048) if cls == "AR" else (0, nose - 0.2, 0.076),
        "Sight": (0, -0.122 if heavy else 0.123, 0.797),
        "MagazineGrip": (0, 0.45, 0.26 - depth),
        "BarrelStart": (0, nose, 0.35),
        "Tip": (0, nose + tube, 0.35),
    }


# Cross sections (distance, centre, half height). A raised spine and
# alternating facets give each blade a real cutting silhouette in profile.
styles = {
    "Dagger": [(0, 0, 0.132), (0.23, 0, 0.153), (0.68, 0, 0.099), (1.12, 0, 0.005)],
    "Butterfly": [(0, 0, 0.093), (0.48, 0.017, 0.101), (0.75, 0.057, 0.067), (0.985, 0.113, 0.005)],
    "Karambit": [
        (0, 0, 0.135),
        (0.29, 0.074, 0.133),
        (0.49, 0.189, 0.092),
        (0.595, 0.358, 0.043),
        (0.624, 0.536, 0.006),
    ],
    "Tanto": [(0, 0, 0.141), (0.79, 0.013, 0.152), (1.127, 0.14, 0.008)],
    "Reaper": [(0, 0, 0.142), (0.31, 0.034, 0.196), (0.64, 0.183, 0.11), (0.806, 0.46, 0.006)],
    "Phantom": [(0, 0, 0.073), (0.42, -0.043, 0.076), (0.69, 0.049, 0.125), (1.27, 0.163, 0.004)],
    "Crystal": [(0, 0, 0.107), (0.381, 0, 0.241), (0.796, 0, 0.114), (1.062, 0, 0.005)],
    "Kunai": [(0, 0, 0.08), (0.177, 0, 0.221), (0.77, 0, 0.007)],
    "Celestial": [(0, 0, 0.139), (0.245, -0.028, 0.134), (0.59, 0.074, 0.197), (1.22, 0.21, 0.003)],
    "Obsidian": [
        (0, 0, 0.136),
        (0.27, 0.037, 0.219),
        (0.51, -0.01, 0.122),
        (0.67, 0.05, 0.163),
        (1.04, 0.104, 0.004),
    ],
    "Sovereign": [(0, 0, 0.11), (0.29, 0, 0.223), (0.414, 0, 0.156), (0.65, 0, 0.185), (1.26, 0, 0.004)],
}


def knife(name, side):
    sections = styles[name]
    k = list(styles).index(name)
    jewel = [
        "Pulse",
        "Rose",
        "Flame",
        "Viridian",
        "Rose",
        "Orchid",
        "Pulse",
        "Flame",
        "Brass",
        "Orchid",
        "Brass",
    ][k]
    outer = "Brass" if k in (8, 10) else "Ice"
    inner = "Black" if k >= 9 else "Alloy" if k < 5 else "Graphite"
    pts, faces = [], []
    for i, (y, z, h) in enumerate(sections):
        t = min(0.036, h * 0.42)
        # Stepped grind catches a narrow secondary highlight down each cheek.
        section = [(0,1),(.72,.49),(1,.20),(.78,-.32),(0,-1),
                   (-.78,-.32),(-1,.20),(-.72,.49)]
        count = len(section)
        pts.extend((width*t, .38+y, z+height*h) for width,height in section)
        if i:
            for j in range(count):
                a,b=count*i+j,count*i+(j+1)%count
                faces.append((a-count,b-count,b,a))
    solid("Blade",inner,pts,faces+[tuple(range(count)),tuple(range(len(pts)-count,len(pts)))])
    for (y, z, h), (y2, z2, h2) in itertools.pairwise(sections):
        panel(
            "Edge",
            outer,
            0.017,
            [
                (0.38 + y, z - h),
                (0.38 + y2, z2 - h2),
                (0.38 + y2, z2 - 0.73 * h2),
                (0.38 + y, z - 0.73 * h),
            ],
            edge=0,
        )
        panel(
            "Rune",
            jewel,
            0.075,
            [
                (0.38 + y, z + 0.43 * h),
                (0.38 + y2, z2 + 0.43 * h2),
                (0.38 + y2, z2 + 0.6 * h2),
                (0.38 + y, z + 0.6 * h),
            ],
            edge=0,
        )
    if k == 1:
        for s, role in [(-1, "Grip"), (1, "Hinge")]:
            box(role, "Graphite", 0.142, 0, s * 0.079, 0.732, 0.111, edge=0.025)
            for j in range(5):
                hoop(
                    role,
                    jewel if j == 4 else "Ink",
                    -0.263 + j * 0.114,
                    s * 0.079,
                    0.037,
                    0.15,
                    0,
                    True,
                    n=8,
                )
    else:
        # Tapered elliptical palm swell, finger relief and inset grip bands.
        profile=[(-0.36,0.078),(-0.29,0.101),(-0.17,0.115),(0,0.12),(0.16,0.108),(0.29,0.09),(0.35,0.081)]
        vertices=[]
        sides=12
        for y,radius in profile:
            for j in range(sides):
                angle=2*PI*j/sides
                vertices.append((math.cos(angle)*radius,y,math.sin(angle)*radius*0.82))
        faces=[tuple(reversed(range(sides))),tuple(range((len(profile)-1)*sides,len(profile)*sides))]
        for ring in range(len(profile)-1):
            for j in range(sides):
                a=ring*sides+j; b=ring*sides+(j+1)%sides
                faces.append((a,b,b+sides,a+sides))
        solid("Grip","Cloth" if k<8 else "Black",vertices,faces,0.004)
        for i in range(5):
            hoop("Grip", "Graphite" if k<8 else outer, -0.22+i*0.105,0,0.103,0.014,n=12)
    if k in (2, 7):
        hoop("Grip", outer, -0.448, 0, 0.169, 0.102, 0.109, True, n=16)
    else:
        hoop("Grip", jewel, -0.326, 0, 0.133, 0.052)
    if k not in (1, 2):
        reach = 0.325 if k in (4, 8, 10) else 0.215
        for d in (-1, 1):
            panel(
                "Guard",
                outer,
                0.157,
                [(0.28, 0), (0.34, d * reach * 0.8), (0.53, d * reach), (0.412, d * 0.048), (0.408, 0)],
            )
        if k in (6, 8, 9, 10):
            for d in (-1, 1):
                panel("Guard", jewel, 0.085, [(0.36, d * 0.124), (0.43, d * 0.225), (0.78, d * 0.303)])
    hoop("Guard", "Ink", 0.347, 0, 0.119, 0.21, 0, True, n=8)
    hoop("Guard", jewel, 0.347, 0, 0.086, 0.228, 0.044, True, n=4)
    # Mirrored polished studs on the outward faces.
    hoop("Guard", outer, 0.347, 0, 0.038, 0.032, 0, True, side * 0.113, n=4)
    return {("LeftGrip" if side < 0 else "RightGrip"): (0, 0, 0), "Pivot": (0, 0.347, 0)}


def hand(side):
    # Local +Y through the palm along a knife handle. Rotate for upright grips.
    box("Palm", "Cloth", 0.131, 0, -0.012, 0.366, 0.315, side * 0.155, 0.046)
    box("Palm", "Graphite", 0.058, -0.02, 0, 0.281, 0.23, side * 0.223, 0.024, rake=0.041)
    box("Palm", "Pulse", 0.011, -0.017, 0, 0.12, 0.034, side * 0.253, 0.003, rake=0.029)
    for i in range(4):
        y = -0.138 + i * 0.092
        a = 0.162 - (0.023 if i == 0 else 0)
        box("Palm", "Ink", 0.285, y, -a, 0.086, 0.097, side * 0.036, 0.029)
        box("Palm", "Cloth", 0.103, y, -0.071, 0.086, 0.181, -side * 0.116, 0.026)
        box("Palm", "Graphite", 0.119, y, -0.141, 0.09, 0.09, side * 0.14, 0.024)
    box("Palm", "Cloth", 0.29, 0.074, 0.126, 0.129, 0.123, side * 0.019, 0.038, rake=-0.047)
    box("Palm", "Ink", 0.138, 0.133, 0.083, 0.119, 0.131, -side * 0.119, 0.03)
    # Sleeve has separate transform from the fist. Its rest length is one stud.
    hoop("Sleeve", "Cloth", -0.5, 0, 0.196, 1, n=10)
    hoop("Sleeve", "Ink", -0.206, 0, 0.215, 0.202, n=10)
    hoop("Sleeve", "Pulse", -0.263, 0, 0.217, 0.02, n=10)
    hoop("Sleeve", "Graphite", -0.6, 0, 0.211, 0.432, n=10)
    return {"Wrist": (side * 0.092, -0.151, -0.015)}


def xyz(p):
    return f"{{{p[0]:.5f},{p[2]:.5f},{-p[1]:.5f}}}"


def group(identifier, handcode, offset, anchors):
    label = identifier + handcode
    rows = []
    for (role, mat), (verts, faces) in batches.items():
        name = label + "_" + role + "_" + mat
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        assert not mesh.validate(), name
        assert len(faces) < 10000
        mesh.materials.append(mats[mat])
        ob = bpy.data.objects.new(name, mesh)
        ob.location = offset
        collection.objects.link(ob)
        bpy.ops.object.select_all(action="DESELECT")
        ob.select_set(True)
        bpy.context.view_layer.objects.active=ob
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(island_margin=0.025)
        bpy.ops.object.mode_set(mode="OBJECT")
        assert mesh.uv_layers.active is not None
        lo = [min(v[i] for v in verts) for i in range(3)]
        hi = [max(v[i] for v in verts) for i in range(3)]
        size = [b - a for a, b in zip(lo, hi)]
        assert min(size) >= 0.001, name
        centre = [(a + b) / 2 for a, b in zip(lo, hi)]
        rows.append(f'{{"{role}","{mat}",{xyz(centre)},{xyz([size[0], -size[1], size[2]])}}},')
    for anchor, pos in anchors.items():
        ob = bpy.data.objects.new(label + "_" + anchor, None)
        ob.empty_display_type = "ARROWS"
        ob.empty_display_size = 0.128
        ob.location = Vector(offset) + Vector(pos)
        collection.objects.link(ob)
    keys = ",".join(f"{k}={xyz(v)}" for k, v in anchors.items())
    manifest.append(label + "={" + keys + ",Meshes={\n" + "\n".join(rows) + "\n}},")
    batches.clear()


manifest = [
    "-- Generated by art/build.py. Offsets relative to each grip, in studs.",
    "return {",
    "Colors={",
]
manifest += ['{}="{}",'.format(*item) for item in palette.items()] + ["},"]
batches = defaultdict(lambda: ([], []))
asset_is_knife=False
for i, name in enumerate([*guns, *styles, "Gauntlet"]):
    asset_is_knife=name in styles
    collection = bpy.data.collections.new(name)
    scene.collection.children.link(collection)
    if name in guns:
        group(name, "", (0, 0, 0), gun(name))
    else:
        for sign, side in [(-1, "L"), (1, "R")]:
            group(
                name, side, (sign * 0.45, 0, 0), hand(sign) if name == "Gauntlet" else knife(name, sign)
            )
    bpy.ops.object.select_all(action="DESELECT")
    for ob in collection.objects:
        ob.select_set(True)
    result = bpy.ops.export_scene.gltf(
        filepath=str(EXPORT / (name + ".glb")),
        use_selection=True,
        export_format="GLB",
        export_yup=True,
        export_animations=False,
        export_cameras=False,
    )
    assert result == {"FINISHED"}
    # Exploded catalog arrangement only in the .blend, never in GLB geometry.
    for ob in collection.objects:
        if name in guns:
            ob.location += Vector((0, (i % 2) * 5.63 - 0.52, -(i // 2) * 2.18))
        else:
            j = i - 6
            side = -1 if ob.location.x < 0 else 1
            ob.location += Vector((0, (j % 3) * 3.22 - 0.43, -9 - (j // 3) * 2.22 + 0.53 * side))
manifest.append("}")
(OUT.parent / "MeshIndex.lua").write_text("\n".join(manifest) + "\n")
bpy.ops.object.select_all(action="DESELECT")
scene.world = bpy.data.worlds.new("Dusk")
scene.world.color = (0.035, 0.052, 0.09)
scene.render.engine = "CYCLES"
scene.cycles.samples = 32
scene.cycles.use_denoising = False
scene.render.resolution_percentage = 100
scene.render.resolution_x = 1800
scene.render.resolution_y = 1280
scene.render.image_settings.file_format = "PNG"
scene.view_settings.view_transform = "AgX"
scene.view_settings.look = "AgX - Medium High Contrast"
camera = bpy.data.objects.new("Plate", bpy.data.cameras.new("Plate"))
scene.collection.objects.link(camera)
scene.camera = camera
camera.data.type = "ORTHO"
lights = []
for idx, (pos, energy, size, tint) in enumerate(
    [
        ((5, -3, 6), 1100, 6, (0.82, 0.91, 1)),
        ((-2, 1, 5), 1350, 5, (0.48, 0.8, 1)),
        ((3, 5, -2), 680, 5, (1, 0.79, 0.61)),
        ((4, 0, -4), 280, 4, (0.51, 0.66, 1)),
    ]
):
    light = bpy.data.lights.new("Studio", type="AREA")
    light.energy = energy
    light.shape = "DISK"
    light.size = size
    light.color = tint
    lamp = bpy.data.objects.new("Panel", light)
    scene.collection.objects.link(lamp)
    lamp.rotation_euler = (-Vector(pos)).to_track_quat("-Z", "Y").to_euler()
    lights.append((lamp, Vector(pos)))
for title, centre, width, height in [
    ("blades", (0, 3.25, -12.4), 10.52, 1580),
    ("arsenal", (0, 2.85, -1.98), 11.05, 1100),
]:
    target = Vector(centre)
    camera.location = target + Vector((12, -2.1, 3.7))
    camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.ortho_scale = width
    scene.render.resolution_y = height
    for lamp, pos in lights:
        lamp.location = pos + target
    scene.render.filepath = "//" + title + ".png"
    if title == "arsenal":
        bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "Deadshift.blend"), compress=True)
    if "--skip-render" not in sys.argv:
        scene.render.filepath = str(OUT / (title + ".png"))
        bpy.ops.render.render(write_still=True)
