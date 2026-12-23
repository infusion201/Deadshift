"""Generate a separate editable animation file from the static mesh library."""

import math
from pathlib import Path

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

out = Path(__file__).resolve().parent
scene = bpy.context.scene
assert scene.objects.get("ButterflyL_Hinge_Graphite"), "Open Deadshift.blend first"
bpy.context.preferences.filepaths.save_version = 0
for group in list(scene.collection.children):
    if group.name not in ("Butterfly", "Karambit"):
        for part in list(group.objects):
            bpy.data.objects.remove(part, do_unlink=True)
        bpy.data.collections.remove(group)
scene.frame_start, scene.frame_end = 1, 96
scene.render.fps = 30
scene.render.resolution_x, scene.render.resolution_y = 960, 640
scene.cycles.samples = 7
scene.render.image_settings.file_format = "PNG"
cam = scene.camera
cam.data.ortho_scale = 8.73
cam.location = (10, -1.6, 3)
cam.rotation_euler = (-cam.location).to_track_quat("-Z", "Y").to_euler()
for light in scene.objects:
    if light.type == "LIGHT":
        light.location -= Vector((0, 2.85, -1.98))


def control(group, name, offset, parent=None):
    obj = bpy.data.objects.new(name, None)
    group.objects.link(obj)
    obj.empty_display_type = "CIRCLE"
    obj.empty_display_size = 0.14
    obj.parent = parent
    obj.location = offset
    return obj


for group in scene.collection.children:
    butterfly = group.name == "Butterfly"
    for sign, side in [(-1, "L"), (1, "R")]:
        key = group.name + side
        hinge = 0.347 if butterfly else -0.448
        grip = control(group, key + "_Inspect", (0, -2.64 if butterfly else 2.04, sign * 1.04))
        ring = control(group, key + "_RingAxis", (0, hinge, 0), grip)
        flip = control(group, key + "_HandleAxis", (0, 0, 0), ring)
        for ob in list(group.objects):
            if not ob.name.startswith(key + "_") or ob in [grip, ring, flip]:
                continue
            ob.parent = flip if "_Hinge_" in ob.name else ring
            ob.location = (
                (0, -hinge, 0) if ob.type == "MESH" or "Grip" in ob.name else (0, 0.347 - hinge, 0)
            )
        for frame in range(1, 98):
            t = (frame - 1) / 96
            # Ease into the reveal, arc the paired models, settle at their rest grips.
            envelope = math.sin(t * math.pi) ** 2
            grip.rotation_euler.y = sign * 0.66 * envelope
            grip.rotation_euler.z = 0.25 * math.sin(t * math.tau)
            grip.location.x = sign * 0.29 * envelope
            grip.location.z = sign * (1.02 + envelope * 0.16)
            grip.keyframe_insert(data_path="rotation_euler", frame=frame)
            grip.keyframe_insert(data_path="location", frame=frame)
            u = max(0, min(1, (t - 0.133) / 0.734))
            phase = (3 - 2 * u) * u * u
            if butterfly:
                flip.rotation_euler.x = sign * 2.79 * math.sin(math.tau * phase)
                ring.rotation_euler.x = sign * 0.67 * math.sin(2 * math.tau * phase)
            else:
                ring.rotation_euler.x = sign * math.tau * phase
            for control_object in (ring, flip):
                control_object.keyframe_insert(data_path="rotation_euler", frame=frame)
scene.frame_set(1)
scene.render.filepath = "//frames/shift-"
bpy.ops.wm.save_as_mainfile(filepath=str(out / "Inspect.blend"), compress=True)

# Recheck framing and ensure the two exhibits stay in separate screen columns.

for frame in range(1, 97):
    scene.frame_set(frame)
    right_edge, left_edge = 0, 1
    for obj in scene.objects:
        if obj.type != "MESH":
            continue
        for vertex in obj.bound_box:
            point = world_to_camera_view(scene, cam, obj.matrix_world @ Vector(vertex))
            assert 0.01 < point.x < 0.99 and 0.01 < point.y < 0.99, (frame, obj.name, point)
            if obj.name.startswith("Butterfly"):
                right_edge = max(right_edge, point.x)
            else:
                left_edge = min(left_edge, point.x)
    assert right_edge < left_edge, (frame, right_edge, left_edge)
print("Verified inspection framing at 96 frames")
