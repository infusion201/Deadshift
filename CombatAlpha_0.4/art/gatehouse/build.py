"""Generate the Gatehouse carbine exterior study. Run with Blender in background."""
from pathlib import Path
import math
import bpy
from mathutils import Vector
out=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
materials={}
for name,rgb,metal,rough in [
    ("Basalt",(.054,.073,.089),.72,.31),("Ceramic",(.25,.32,.34),.61,.38),
    ("Grip",(.038,.044,.05),.18,.64),("Amber",(.94,.32,.054),.42,.32),
    ("Edge",(.49,.56,.57),.83,.26),("Glass",(.085,.32,.37),.57,.16)]:
    mat=bpy.data.materials.new(name)
    mat.diffuse_color=(*rgb,1)
    mat.use_nodes=True
    node=mat.node_tree.nodes.get("Principled BSDF")
    node.inputs["Base Color"].default_value=(*rgb,1)
    node.inputs["Metallic"].default_value=metal
    node.inputs["Roughness"].default_value=rough
    materials[name]=mat
def shell(role,name,points,width,material,x=0,bevel=.018):
    # Mesh-local art coordinates. Each exterior plate has UV islands on both
    # visible cheeks and a continuous strip around its perimeter.
    signed=sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(points,points[1:]+points[:1]))
    if signed<0: points=list(reversed(points))
    n=len(points)
    vertices=[(x+side*width/2,y,z) for side in (-1,1) for y,z in points]
    faces=[tuple(reversed(range(n))),tuple(range(n,2*n))]
    faces.extend((i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n))
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    mesh.update()
    ob=bpy.data.objects.new(role+"_"+name,mesh)
    scene.collection.objects.link(ob)
    mesh.materials.append(materials[material])
    uv=mesh.uv_layers.new()
    for poly in mesh.polygons:
        for j,l in enumerate(poly.loop_indices):
            v=vertices[mesh.loops[l].vertex_index]
            uv.data[l].uv=((v[1]+2)/5,(v[2]+1)/3) if poly.index<2 else ((poly.index-2+(j in (1,2)))/n,.85+.1*(j>=2))
    mod=ob.modifiers.new("Softened edges","BEVEL")
    mod.width=bevel
    mod.segments=2
    norm=ob.modifiers.new("Face normals","WEIGHTED_NORMAL")
    ob["Slot"]=role
    return ob
def strip(role,name,y,z,l,h,width,mat,x=0):
    shell(role,name,[(y,z),(y+l,z),(y+l+h*.28,z+h),(y+h*.28,z+h)],width,mat,x,min(h*.15,.012))
shell("Body","Spine",[(-.54,.20),(-.26,.09),(.48,.09),(.77,.24),(.69,.53),(-.42,.53),(-.55,.44)],.32,"Basalt")
shell("Body","Shield",[(-.48,.36),(-.31,.19),(.31,.19),(.58,.39),(.50,.48),(-.36,.48)],.36,"Ceramic")
for side in (-1,1):
    strip("Body","Insignia",-.29,.26,.22,.05,.008,"Amber",side*.184)
    for i in range(3):
        strip("Body","Index",.08+i*.085,.32,.037,.075,.008,"Edge",side*.184)
shell("Stock","Heel",[(-1.53,-.12),(-1.39,-.15),(-1.25,.05),(-.62,.27),(-.49,.28),(-.49,.43),(-1.45,.43),(-1.53,.35)],.26,"Basalt")
strip("Stock","Comb",-1.40,.36,.66,.11,.30,"Ceramic")
strip("Stock","Butt",-1.58,-.11,.09,.51,.31,"Grip")
shell("Grip","Rear",[(-.39,-.48),(-.19,-.52),(-.04,.13),(-.28,.15)],.21,"Grip")
for i in range(4):
    strip("Grip","Rib",-.32+.025*i,-.41+.097*i,.15,.029,.22,"Basalt")
shell("Magazine","Pack",[(.13,.12),(.48,.12),(.52,-.22),(.66,-.48),(.39,-.60),(.19,-.30)],.24,"Basalt")
for i in range(3):
    strip("Magazine","PressedRib",.21+i*.082,-.34,.034,.34,.25,"Ceramic")
strip("Magazine","Foot",.37,-.59,.25,.07,.27,"Grip")
shell("Barrel","Shroud",[(.57,.18),(1.49,.18),(1.60,.26),(1.55,.45),(.72,.51),(.56,.42)],.27,"Ceramic")
for side in (-1,1):
    for i in range(5):
        strip("Barrel","Vent",.72+i*.15,.26,.085,.105,.012,"Basalt",side*.14)
strip("Barrel","Collar",1.52,.26,.27,.14,.17,"Basalt")
shell("Muzzle","Cap",[(1.71,.23),(1.96,.23),(2.02,.28),(2.02,.39),(1.94,.43),(1.71,.42)],.21,"Basalt")
strip("Muzzle","Band",1.79,.24,.045,.17,.22,"Edge")
strip("Underbarrel","Stop",.89,.066,.35,.11,.245,"Grip")
strip("Optic","Shoe",-.12,.52,.38,.07,.21,"Basalt")
for side in (-1,1):
    shell("Optic","Arch",[(-.05,.58),(.03,.78),(.21,.78),(.18,.58)],.045,"Basalt",side*.098)
strip("Optic","Bridge",.025,.77,.176,.035,.225,"Ceramic")
strip("Module","Pod",1.03,.37,.24,.096,.10,"Basalt",.175)
strip("Module","Lens",1.24,.39,.024,.059,.091,"Glass",.178)
for x in (-.052,.052):
    strip("Iron","RearNotch",-.34,.52,.06,.104,.023,"Basalt",x)
strip("Iron","Post",1.42,.45,.043,.17,.024,"Edge")
anchors={"RightGrip":(-.22,-.12),"LeftGrip":(.98,.12),"Sight":(.13,.68),"MagazineGrip":(.31,-.23),"Tip":(2.02,.33)}
for name,(y,z) in anchors.items():
    ob=bpy.data.objects.new(name,None)
    scene.collection.objects.link(ob)
    ob.location=(0,y,z)
    ob.empty_display_size=.04
bpy.ops.export_scene.gltf(filepath=str(out/"Gatehouse.glb"),export_extras=True,export_animations=False)
scene.world=bpy.data.worlds.new("Slate")
scene.world.color=(.052,.065,.08)
for location,energy,size in [((3,-2,5),490,4),((-2,2,3),440,3),((2,3,-1),180,2.3)]:
    bpy.ops.object.light_add(type="AREA",location=location)
    ob=bpy.context.object
    ob.rotation_euler=(-ob.location).to_track_quat("-Z","Y").to_euler()
    ob.data.energy=energy
    ob.data.shape="DISK"
    ob.data.size=size
bpy.ops.object.camera_add(location=(5,1.95,1.30))
cam=bpy.context.object
cam.rotation_euler=(Vector((0,.21,.12))-cam.location).to_track_quat("-Z","Y").to_euler()
cam.data.type="ORTHO"
cam.data.ortho_scale=4.30
scene.camera=cam
scene.render.engine="CYCLES"
scene.cycles.samples=24
scene.cycles.use_denoising=False
scene.render.resolution_x,scene.render.resolution_y=960,540
scene.render.resolution_percentage=100
scene.render.filepath="//Gatehouse.png"
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/"Gatehouse.blend"),compress=True)
bpy.ops.render.render(write_still=True)
