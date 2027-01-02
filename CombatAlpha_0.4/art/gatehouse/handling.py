"""Retarget the existing finger-weighted handling source to the Gatehouse grip."""
from pathlib import Path
import math
import bpy
from mathutils import Vector, Matrix
out=Path(__file__).resolve().parent
scene=bpy.context.scene
rig=scene.objects["RaptorHandling"]
for ob in list(scene.objects):
    if ob.name.startswith("Raptor_"): bpy.data.objects.remove(ob,do_unlink=True)
with bpy.data.libraries.load(str(out/'Gatehouse.blend')) as (src,dst):
    dst.objects=[n for n in src.objects if n.split('_')[0] in {'Body','Magazine','Stock','Grip','Barrel','Muzzle','Underbarrel','Optic','Module'}]
right=Vector((0,-.22,-.12))
for ob in dst.objects:
    if ob.type!='MESH': continue
    scene.collection.objects.link(ob)
    ob.parent=rig
    ob.location-=right
    group=ob.vertex_groups.new(name="Magazine" if ob['Slot']=='Magazine' else "Receiver")
    group.add(list(range(len(ob.data.vertices))),1,'REPLACE')
    ob.modifiers.new("Handling","ARMATURE").object=rig
# Move the supporting chain to the forward stop while preserving the primary grip.
shift=Vector((0,.98,.12))-right-Vector((0,.987,-.048))
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode='EDIT')
for bone in rig.data.edit_bones:
    if bone.name.endswith('L'):
        bone.head+=shift;bone.tail+=shift
bpy.ops.object.mode_set(mode='OBJECT')
for ob in scene.objects:
    if ob.name.startswith("GauntletL"): ob.location+=shift
profiles={"Fire":(.80,.86),"ADS":(.90,.78),"Reload":(1.06,1.18),"EmptyReload":(1.10,1.24),
          "Equip":(.90,.84),"Holster":(.86,.91),"Sprint":(.93,.73),"Slide":(.94,.82),"Inspect":(1.1,1.21)}
rows=['-- Blender-evaluated Gatehouse handling offsets.','return {']
axis=Matrix.Rotation(-math.pi/2,4,'X')
for name,(travel,roll) in profiles.items():
    action=bpy.data.actions[name].copy();action.name="Gatehouse"+name
    action.use_fake_user=True
    for curve in action.fcurves:
        if '"Root"' not in curve.data_path: continue
        amplitude=travel if curve.data_path.endswith('location') else roll
        for key in curve.keyframe_points:
            key.co.y*=amplitude;key.handle_left.y*=amplitude;key.handle_right.y*=amplitude
    rig.animation_data.action=action
    rows.append(name+'={')
    start,end=action.frame_range
    for i in range(25):
        f=start+(end-start)*i/24
        scene.frame_set(int(f),subframe=f%1)
        joint=rig.pose.bones['Root']
        transform=axis@joint.matrix@joint.bone.matrix_local.inverted()@axis.inverted()
        values=list(transform.translation)+[transform[r][c] for r in range(3) for c in range(3)]
        rows.append('CFrame.new('+','.join(format(n,'.5f') for n in values)+'),')
    rows.append('},')
rows.append('}')
(out.parent.parent/'GateTakes.lua').write_text('\n'.join(rows)+'\n')
rig.animation_data.action=bpy.data.actions['GatehouseEmptyReload']
scene.frame_set(1)
scene.render.resolution_percentage=100
scene.render.filepath='//Handling.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'GatehouseHandling.blend'),compress=True)
