"""Generate exterior variant meshes, gallery plates and Roblox placement index."""
from pathlib import Path
import json,math
import bpy
from mathutils import Vector
out=Path(__file__).resolve().parent
scene=bpy.context.scene
catalog=json.loads((out.parent.parent/'catalog/catalog.json').read_text())[0]['entries']
slots=dict(zip(('Barrel / body','Stock / body','Muzzle','Mag. / ammo','Underbarrel','Rear grip','Optic','Laser'),('Barrel','Stock','Muzzle','Magazine','Underbarrel','Grip','Optic','Module')))
base=[o for o in scene.objects if o.type=="MESH"]
kits={"Factory":base}
def plate(points,width,mat,x=0):
    signed=sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(points,points[1:]+points[:1]))
    if signed<0: points=list(reversed(points))
    n=len(points)
    mesh=bpy.data.meshes.new(mat)
    mesh.from_pydata([(x+s*width/2,y,z) for s in (-1,1) for y,z in points],[],[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)])
    mesh.update()
    uv=mesh.uv_layers.new()
    for p in mesh.polygons:
        for j,k in enumerate(p.loop_indices):
            v=mesh.vertices[mesh.loops[k].vertex_index].co
            uv.data[k].uv=((v.y+2)/5,(v.z+1)/3) if p.index<2 else ((p.index-2+(j in (1,2)))/n,.84+.12*(j>=2))
    ob=bpy.data.objects.new("Plate",mesh)
    scene.collection.objects.link(ob)
    mesh.materials.append(bpy.data.materials[mat])
    mod=ob.modifiers.new("Edge","BEVEL");mod.width=.009;mod.segments=2
    ob.modifiers.new("Normals","WEIGHTED_NORMAL")
    return ob
def block(y,z,l,h,w,mat,x=0):
    return plate([(y,z),(y+l,z),(y+l,z+h),(y,z+h)],w,mat,x)
def wheel(y,z,r,w,mat,x=0,n=12):
    return plate([(y+math.cos(i*math.tau/n)*r,z+math.sin(i*math.tau/n)*r) for i in range(n)],w,mat,x)
counts={}
for index,e in enumerate(catalog,1):
    key='Gate%02d'%index
    slot=slots[e['slot']]
    j=counts.get(slot,0);counts[slot]=j+1
    obs=[]
    if slot=='Barrel':
        end=[1.50,1.33,1.67,1.59,1.46][j]
        obs.append(plate([(.55,.23),(.68,.16),(end-.1,.18),(end,.26),(end,.42),(.70,.48),(.55,.40)],.27,'Ceramic'))
        for side in (-1,1):
            for n in range([4,2,5,3,4][j]):
                y=.76+n*.135
                obs.append(plate([(y,.26),(y+.07,.26),(y+.12,.38),(y+.045,.38)],.018,'Basalt',side*.14))
        obs.append(block(end-.05,.28,1.76-end,.12,.15,'Basalt'))
    elif slot=='Stock':
        back=[-1.50,-1.45,-1.37,-1.55,-1.19][j]
        obs.append(plate([(back,.28),(-.51,.23),(-.48,.40),(back+.10,.47)],.23,'Basalt'))
        obs.append(block(back,-.07,.10,.48,.27,'Grip'))
        if j in (1,3): obs.append(block(back+.08,.36,.55,.13,.29,'Ceramic'))
        if j!=4: obs.append(plate([(back+.06,-.06),(back+.24,-.04),(-.59,.24),(-.82,.24)],.18,'Ceramic'))
        if j==2: obs.append(block(back+.15,.16,.19,.05,.22,'Amber'))
    elif slot=='Muzzle':
        length=[.37,.52,.27,.23,.33,.16][j]
        obs.append(plate([(1.70,.25),(1.75,.21),(1.70+length,.24),(1.70+length,.42),(1.75,.45),(1.70,.41)],.21,'Basalt'))
        for n in range([2,4,3,2,3,1][j]):
            y=1.75+n*.075
            obs.append(block(y,.24,.021,.18,.222,'Edge' if j<2 else 'Ceramic'))
    elif slot=='Magazine':
        if j>=4:
            for side in ((0,) if j==4 else (-1,1)):
                x=side*.15
                obs.append(wheel(.43,-.36,.28,.21,'Basalt',x))
                obs.append(wheel(.43,-.36,.18,.23,'Ceramic',x))
            obs.append(block(.26,-.23,.23,.38,.21,'Grip'))
        else:
            bottom=[-.55,-.32,-.72,-.46][j]
            obs.append(plate([(.14,.14),(.46,.14),(.49,-.13),(.62,bottom),(.37,bottom-.06),(.20,-.29)],.23,'Basalt'))
            for n in range(j+1):
                obs.append(block(.23+n*.055,bottom+.10,.025,.23,.24,'Ceramic'))
            obs.append(block(.35,bottom-.055,.26,.06,.25,'Amber' if j==3 else 'Grip'))
    elif slot in ('Grip','Underbarrel'):
        y=-.15 if slot=='Grip' else 1.07
        z=.14 if slot=='Grip' else .18
        length=([.56,.51,.47,.43] if slot=='Grip' else [.45,.40,.21,.49,.38,.17])[j]
        rake=([-.15,-.11,-.19,-.08] if slot=='Grip' else [0,-.17,-.08,.04,-.11,-.16])[j]
        obs.append(plate([(y-.10,z),(y+.13,z),(y+.10+rake,z-length),(y-.08+rake,z-length-.03)],.205,'Grip'))
        for n in range(j%3+1):
            obs.append(block(y-.07+rake*.7,z-length+.05+n*.065,.13,.026,.215,'Ceramic'))
    elif slot=='Optic':
        length=[.14,.21,.25,.40,.46,.48,.55,.68][j]
        obs.append(block(-.10,.50,.33,.10,.20,'Basalt'))
        for side in (-1,1):
            obs.append(plate([(-.065,.58),(-.04,.74),(.005,.81),(-.04+length,.81),(-.04+length,.59)],.034,'Ceramic',side*(.085+j*.004)))
        obs.append(block(-.025,.79,length-.018,.034,.20+j*.009,'Basalt'))
        if j>=3: obs.append(block(.01,.73,.085,.10,.24,'Amber' if j==4 else 'Basalt'))
    else:
        obs.append(plate([(.96,.32),(1.23,.32),(1.29,.38),(1.23,.46),(.98,.46)],.12,'Basalt',.16))
        obs.append(block(1.22,.35,.06,.055,.125,['Amber','Glass','Edge','Ceramic'][j],.16))
        for n in range(j+1): obs.append(block(.97+n*.055,.435,.024,.036,.12,'Ceramic',.16))
    for n,ob in enumerate(obs): ob.name=f"{key}_{n:02d}";ob["Slot"]=slot
    kits[key]=obs
scene.render.resolution_x,scene.render.resolution_y=480,270
scene.cycles.samples=10
folder=out/"options";folder.mkdir(exist_ok=True)
lua=['-- Generated by art/gatehouse/variants.py','return {']
for key,obs in kits.items():
    bpy.ops.object.select_all(action="DESELECT")
    lua.append(key+'={')
    for ob in obs:
        ob.select_set(True)
        b=[ob.matrix_world@Vector(v) for v in ob.bound_box]
        low=Vector(tuple(min(v[i] for v in b) for i in range(3)))
        high=Vector(tuple(max(v[i] for v in b) for i in range(3)))
        x,y,z=(low+high)/2;w,l,h=high-low
        rgba=ob.data.materials[0].diffuse_color
        rgb=[round(255*min(1,v**(1/2.2))) for v in rgba[:3]]
        lua.append('{%s,%s,{%.5f,%.5f,%.5f},{%.5f,%.5f,%.5f},{%d,%d,%d}},'%(json.dumps(ob.name),json.dumps(ob["Slot"]),x,z,-y,w,h,l,*rgb))
    lua.append('},')
    if key!="Factory": bpy.ops.export_scene.gltf(filepath=str(folder/(key+'.glb')),use_selection=True,export_extras=True)
lua.append('}');(out.parent.parent/'GateMeshIndex.lua').write_text('\n'.join(lua)+'\n')
def show(obs):
    allow=set(obs)
    for group in kits.values():
        for ob in group: ob.hide_render=ob not in allow
for title,keys in [('Mobility',['Gate02','Gate10','Gate18','Gate33','Gate41']),('Precision',['Gate03','Gate09','Gate13','Gate24','Gate39'])]:
    from_slots={ob['Slot'] for key in keys for ob in kits[key]}
    show([ob for ob in base if ob['Slot'] not in from_slots and ob['Slot'] not in ('Optic','Module') and not (ob['Slot']=='Iron' and 'Optic' in from_slots)]+[ob for key in keys for ob in kits[key]])
    scene.render.filepath=str(out/(title+'.png'));bpy.ops.render.render(write_still=True)
for slot in counts:
    groups=[obs for key,obs in kits.items() if key!='Factory' and obs[0]['Slot']==slot]
    obs=[ob for group in groups for ob in group]
    show(obs)
    for i,group in enumerate(groups):
        pts=[Vector(v) for ob in group for v in ob.bound_box]
        center=Vector(tuple((min(v[k] for v in pts)+max(v[k] for v in pts))/2 for k in range(3)))
        for ob in group: ob.location=Vector((0,(i%3-1)*1.6,(1-i//3)*.95)) - center
    scene.camera.location=(5,1.35,1.3);scene.camera.rotation_euler=(-scene.camera.location).to_track_quat("-Z","Y").to_euler()
    scene.camera.data.ortho_scale=5.1
    scene.render.filepath=str(out/(slot+'.png'));bpy.ops.render.render(write_still=True)
    for ob in obs: ob.location=(0,0,0)
show([ob for ob in base if ob['Slot'] not in ('Optic','Module')])
scene.camera.location=(5,1.95,1.30)
scene.camera.rotation_euler=(Vector((0,.21,.12))-scene.camera.location).to_track_quat('-Z','Y').to_euler()
scene.camera.data.ortho_scale=4.30
scene.render.filepath=str(out/'Factory.png');bpy.ops.render.render(write_still=True)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'GatehouseCatalog.blend'),compress=True)
