"""Build a rigged paired-blade presentation take using the original mesh library.
Run: blender -b Deadshift.blend -P crown.py
"""
import math
from pathlib import Path
import bpy
from mathutils import Vector

out=Path(__file__).resolve().parent
scene=bpy.context.scene
keep={"Gauntlet","Sovereign"}
for collection in list(scene.collection.children):
    if collection.name not in keep:
        for ob in list(collection.objects):
            if ob.type not in {"CAMERA","LIGHT"}:
                bpy.data.objects.remove(ob,do_unlink=True)
for ob in list(scene.objects):
    if ob.type=="MESH" and not ob.name.startswith(("Gauntlet","Sovereign")):
        bpy.data.objects.remove(ob,do_unlink=True)
meshes=[o for o in scene.objects if o.type=="MESH"]
assert meshes and any(o.name.startswith("Gauntlet") for o in meshes)
arm=bpy.data.armatures.new("PairedGrips")
rig=bpy.data.objects.new("CrownFlourish",arm)
scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.mode_set(mode="EDIT")
def bone(name,head,tail,parent=None):
    b=arm.edit_bones.new(name)
    b.head=head
    b.tail=tail
    if parent: b.parent=arm.edit_bones[parent]
bone("Root",(0,0,-.3),(0,0,0))
for side,sign in (("L",-1),("R",1)):
    x=sign*.82
    bone("Forearm"+side,(x,-1,0),(x,-.15,0),"Root")
    bone("Hand"+side,(x,-.15,0),(x,.15,0),"Forearm"+side)
    bone("Grip"+side,(x,0,0),(x,.38,0),"Hand"+side)
    for i,digit in enumerate(("Index","Middle","Ring","Little")):
        y=-.138+.092*i
        bone(digit+side,(x+sign*.15,y,-.12),(x-sign*.116,y,-.16),"Hand"+side)
        bone(digit+"Tip"+side,(x-sign*.116,y,-.16),(x-sign*.14,y,-.05),digit+side)
    bone("Thumb"+side,(x+sign*.13,.074,.126),(x-sign*.12,.133,.083),"Hand"+side)
bpy.ops.object.mode_set(mode="OBJECT")

def shells(mesh):
    # Mesh batches contain disconnected bevelled plates. Rigid-weight each
    # complete segment so adjacent digit joints cannot tear a plate apart.
    links=[[] for _ in mesh.vertices]
    for edge in mesh.edges:
        a,b=edge.vertices
        links[a].append(b)
        links[b].append(a)
    todo=set(range(len(links)))
    while todo:
        stack=[todo.pop()]
        indices=[]
        while stack:
            a=stack.pop()
            indices.append(a)
            for b in links[a]:
                if b in todo:
                    todo.remove(b)
                    stack.append(b)
        yield indices
for ob in meshes:
    side=ob.name.split("_")[0][-1]
    assert side in "LR"
    # Source mesh vertices are local to the grip origin.
    ob.parent=None
    ob.location=((-.82 if side=="L" else .82),0,0)
    ob.rotation_euler=(0,0,0)
    group=ob.vertex_groups.new(name=("Grip" if ob.name.startswith("Sovereign") else
                                     "Forearm" if "_Sleeve_" in ob.name else "Hand")+side)
    group.add(list(range(len(ob.data.vertices))),1.0,"REPLACE")
    if "_Palm_" in ob.name:
        sign=-1 if side=="L" else 1
        for indices in shells(ob.data):
            center=sum((ob.data.vertices[i].co for i in indices),Vector())/len(indices)
            if center.x*sign>.145: continue
            if center.z>.045:
                joint="Thumb"
            else:
                index=max(0,min(3,round((center.y+.138)/.092)))
                joint=("Index","Middle","Ring","Little")[index]
                if center.x*sign<-.07: joint+="Tip"
            group.remove(indices)
            target=ob.vertex_groups.get(joint+side) or ob.vertex_groups.new(name=joint+side)
            target.add(indices,1.0,"REPLACE")
    ob.parent=rig
    mod=ob.modifiers.new("Articulated grips","ARMATURE")
    mod.object=rig
scene.frame_start,scene.frame_end=1,49
scene.render.fps=48
# Anticipation, staggered turn, edge presentation, settle and recover.
for side,sign in (("L",-1),("R",1)):
    for frame,lift,roll,fan in [(1,0,0,0),(8,-5,-10,-6),(18,14,38,12),(27,18,63,18),
                                 (34,17,58,14),(42,6,15,5),(49,0,0,0)]:
        key=frame+(2 if side=="L" and frame not in (1,49) else 0)
        for name,angles in (("Forearm",(lift*.48,sign*roll*.28,sign*fan)),
                            ("Hand",(lift*.52,sign*roll*.72,-sign*fan*.35))):
            joint=rig.pose.bones[name+side]
            joint.rotation_mode="XYZ"
            joint.rotation_euler=[math.radians(a) for a in angles]
            joint.keyframe_insert(data_path="rotation_euler",frame=key)
        for i,digit in enumerate(("Index","Middle","Ring","Little","Thumb")):
            joint=rig.pose.bones[digit+side]
            joint.rotation_mode="XYZ"
            joint.rotation_euler.z=math.radians(sign * (roll/63) * (6-i))
            joint.keyframe_insert(data_path="rotation_euler",frame=key)
for name,frame in (("Grip",1),("ShowEdge",27),("Ready",49)):
    scene.timeline_markers.new(name,frame=frame)
rig.animation_data.action.name="CrownFlourish"
scene.frame_set(1)
bpy.ops.object.select_all(action="DESELECT")
for ob in [rig,*meshes]: ob.select_set(True)
bpy.ops.export_scene.fbx(filepath=str(out/"CrownFlourish.fbx"),use_selection=True,
    add_leaf_bones=False,bake_anim_use_all_actions=False,bake_anim_use_nla_strips=False)
camera=scene.camera
camera.location=(.3,-3.1,5)
camera.rotation_euler=(Vector((0,.32,0))-camera.location).to_track_quat("-Z","Y").to_euler()
camera.data.type="ORTHO"
camera.data.ortho_scale=4.7
scene.render.engine="CYCLES"
scene.cycles.samples=20
scene.cycles.use_denoising=False
scene.render.resolution_x,scene.render.resolution_y=480,320
scene.render.resolution_percentage=100
for i,light in enumerate([o for o in scene.objects if o.type=="LIGHT"]):
    light.location=((i-1)*2,-1,3+i*.5)
    light.rotation_euler=(-light.location).to_track_quat("-Z","Y").to_euler()
scene.render.image_settings.file_format="PNG"
scene.render.filepath="//frames/crown-"
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"CrownFlourish.blend"),compress=True)
# Sample the authored grip matrices relative to rest, converted from Blender Z-up to Studio Y-up.
from mathutils import Matrix
axis=Matrix.Rotation(-math.pi/2,4,"X")
rows=["-- Generated by art/crown.py; grip-local samples of CrownFlourish.", "return {"]
for side in ("L","R"):
    rows.append(side+"={")
    for frame in range(1,50,2):
        scene.frame_set(frame)
        grip=rig.pose.bones["Grip"+side]
        rest=grip.bone.matrix_local
        delta=axis @ (Matrix.Translation(-rest.translation) @ grip.matrix @ rest.inverted() @ Matrix.Translation(rest.translation)) @ axis.inverted()
        vals=list(delta.translation)+[delta[r][c] for r in range(3) for c in range(3)]
        rows.append("CFrame.new("+",".join(format(v,".5f") for v in vals)+"),")
    rows.append("},")
rows.append("}")
(out.parent/"CrownTake.lua").write_text("\n".join(rows)+"\n")
