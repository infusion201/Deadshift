"""Build the editable Raptor handling rig from the finger-weighted Crown gauntlets.
Run after crown.py: blender -b art/CrownFlourish.blend -P art/handling.py
"""
from pathlib import Path
from math import radians
import bpy
from mathutils import Vector, Matrix

root=Path(__file__).resolve().parent
scene=bpy.context.scene
rig=scene.objects["CrownFlourish"]
rig.name="RaptorHandling"
rig.animation_data_clear()
for bone in rig.pose.bones:
    bone.matrix_basis=Matrix.Identity(4)
for ob in list(scene.objects):
    if ob.name.startswith("Sovereign"): bpy.data.objects.remove(ob,do_unlink=True)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode="EDIT")
# Move both chains and their weighted meshes to the exported Raptor grip sockets.
offsets={"L":Vector((.82,.987,-.048)),"R":Vector((-.82,0,0))}
for bone in rig.data.edit_bones:
    if bone.name[-1] in offsets:
        off=offsets[bone.name[-1]]
        bone.head+=off
        bone.tail+=off
for name,head,tail in [("Receiver",(0,0,0),(0,.4,0)),("Magazine",(0,.45,-.41),(0,.45,-.16))]:
    bone=rig.data.edit_bones.new(name)
    bone.head=head
    bone.tail=tail
    bone.parent=rig.data.edit_bones["Root" if name=="Receiver" else "Receiver"]
bpy.ops.object.mode_set(mode="OBJECT")
for ob in scene.objects:
    if ob.type=="MESH" and ob.name.startswith("Gauntlet"):
        ob.location+=offsets[ob.name.split("_")[0][-1]]
with bpy.data.libraries.load(str(root/"Deadshift.blend")) as (src,dst):
    dst.objects=[name for name in src.objects if name.startswith("Raptor_")]
for ob in dst.objects:
    if ob.type!="MESH": continue
    scene.collection.objects.link(ob)
    ob.parent=rig
    ob.matrix_basis=Matrix.Identity(4)
    g=ob.vertex_groups.new(name="Magazine" if "_Magazine_" in ob.name else "Receiver")
    g.add(list(range(len(ob.data.vertices))),1,"REPLACE")
    mod=ob.modifiers.new("Receiver joints","ARMATURE")
    mod.object=rig
# Transform offsets are authored in model space and converted into bone-local
# channels. The root moves gun and wrists together through recoil and sighting.
def key(name,frame,offset=(0,0,0),angles=(0,0,0)):
    joint=rig.pose.bones[name]
    basis=joint.bone.matrix_local.to_3x3()
    joint.location=basis.inverted() @ Vector(offset)
    joint.rotation_mode="XYZ"
    from mathutils import Euler
    joint.rotation_euler=(basis.inverted() @ Euler(tuple(radians(a) for a in angles)).to_matrix() @ basis).to_euler()
    joint.keyframe_insert(data_path="location",frame=frame)
    joint.keyframe_insert(data_path="rotation_euler",frame=frame)
out=root/"handling"
out.mkdir(exist_ok=True)
def export(name):
    bpy.ops.object.select_all(action="DESELECT")
    for ob in scene.objects:
        if ob==rig or (ob.type=="MESH" and ob.parent==rig): ob.select_set(True)
    rig.animation_data.action.name=name
    rig.animation_data.action.use_fake_user=True
    bpy.ops.export_scene.fbx(filepath=str(out/(name+".fbx")),use_selection=True,add_leaf_bones=False,
        bake_anim_use_all_actions=False,bake_anim_use_nla_strips=False)
def fresh():
    rig.animation_data_clear()
    for joint in rig.pose.bones: joint.matrix_basis=Matrix.Identity(4)
for name,poses in {
    "Equip":[(1,(.12,-.5,-.6),(-22,33,-15)),(9,(.04,-.1,-.18),(-9,12,-6)),(14,(0,.025,.025),(2,-2,1)),(18,(0,0,0),(0,0,0))],
    "Holster":[(1,(0,0,0),(0,0,0)),(5,(.02,.025,.035),(3,-3,0)),(13,(.13,-.35,-.58),(-20,40,-12))],
    "Fire":[(1,(0,0,0),(0,0,0)),(2,(.006,-.13,.02),(4.4,-1.4,.7)),(4,(0,-.055,.01),(1.6,.6,0)),(7,(0,0,0),(0,0,0))],
    "ADS":[(1,(0,0,0),(0,0,0)),(6,(-.18,-.08,.09),(-2,3,0)),(13,(-.38,.02,.16),(0,0,0))],
    "Inspect":[(1,(0,0,0),(0,0,0)),(7,(0,-.04,-.06),(-4,-7,0)),(19,(-.14,-.18,.14),(12,36,22)),(31,(-.12,-.16,.13),(9,29,18)),(42,(0,0,0),(0,0,0))],
    "Sprint":[(1,(.03,-.07,-.15),(-9,17,12)),(8,(.06,-.09,-.20),(-11,18,14)),(16,(.02,-.055,-.14),(-8,15,10)),(24,(.03,-.07,-.15),(-9,17,12))],
    "Slide":[(1,(0,0,0),(0,0,0)),(6,(.09,.03,.08),(6,6,-12)),(15,(.05,0,.03),(3,3,-8)),(30,(0,0,0),(0,0,0))],
}.items():
    fresh()
    for f,pos,angle in poses: key("Root",f,pos,angle)
    scene.frame_end=poses[-1][0]
    export(name)
for empty in [False,True]:
    fresh()
    scene.frame_end=106 if empty else 92
    # The same support hand takes the magazine, breaks contact below the
    # receiver, seats it and returns. An empty reload adds a bolt-hand stroke.
    poses=[(1,0,0,0),(9,.18,0,8),(21,1,0,16),(27,1,.10,18),(43,1,.55,22),
           (55,1,.48,20),(68,1,.09,18),(71,1,0,15),(75,.86,0,12)]
    if empty: poses.extend([(85,.55,0,11),(92,.48,0,7)])
    poses.append((scene.frame_end,0,0,0))
    for frame,reach,drop,roll in poses:
        key("Root",frame,(0,-roll*.003,roll*.003),(roll*.19,roll,-roll*.16))
        reachpos=Vector((0,-.537,-.362))*reach+Vector((-.12*drop,-.15*drop,-drop))
        if empty and frame in (85,92):
            reachpos=Vector((-.12,-.65 if frame==85 else -.84,.34))
        key("ForearmL",frame,reachpos)
        key("HandL",frame,angles=(reach*7,0,-reach*4))
        key("Magazine",frame,(-.12*drop,-.15*drop,-drop))
        for digit in ("Index","Middle","Ring","Little","Thumb"):
            key(digit+"L",frame,angles=(0,0,4*reach))
    export("EmptyReload" if empty else "Reload")
scene.render.fps=48
for marker in list(scene.timeline_markers): scene.timeline_markers.remove(marker)
for name,frame in [("Grip",21),("MagOut",27),("MagIn",71),("Ready",106)]: scene.timeline_markers.new(name,frame=frame)
scene.camera.location=(3.2,-2,2)
scene.camera.rotation_euler=(Vector((0,.4,.05))-scene.camera.location).to_track_quat("-Z","Y").to_euler()
scene.camera.data.ortho_scale=4.25
scene.frame_set(1)
scene.render.filepath="//frames/reload-"
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"RaptorHandling.blend"),compress=True)
