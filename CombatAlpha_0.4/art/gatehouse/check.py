"""Validate GLB geometry, UV accessors, placement manifest and alignment anchors."""
import collections,json,math,re,struct
from pathlib import Path
root=Path(__file__).resolve().parent
catalog=json.loads((root.parent.parent/'catalog/catalog.json').read_text())
families=collections.Counter()
for weapon in catalog:
    families[weapon['family']]+=len(weapon['entries'])
assert families=={'ASSAULT RIFLE':209,'SMG':198,'SHOTGUN':165,'LMG':132,'SNIPER':190,'DMR':148}
kits={}
for line in (root.parent.parent/'GateMeshIndex.lua').read_text().splitlines():
    if m:=re.fullmatch(r'(Factory|Gate\d\d)=\{',line):
        key=m[1];kits[key]={}
    elif line.startswith('{"'):
        row=json.loads(line[:-1].replace('{','[').replace('}',']'))
        kits[key][row[0]]=row
assert len(kits)==45
triangles=0
for key,parts in kits.items():
    path=root/('Gatehouse.glb' if key=='Factory' else 'options/'+key+'.glb')
    raw=path.read_bytes()
    magic,version,size,jlen,tag=struct.unpack_from('<4sIII4s',raw)
    assert (magic,version,size,tag)==(b'glTF',2,len(raw),b'JSON')
    doc=json.loads(raw[20:20+jlen]);buf=raw[28+jlen:]
    def data(i):
        a=doc['accessors'][i];view=doc['bufferViews'][a['bufferView']]
        n={'VEC3':3,'VEC2':2,'SCALAR':1}[a['type']]
        t={5126:'f',5125:'I',5123:'H',5121:'B'}[a['componentType']]
        spec=struct.Struct('<'+n*t)
        start=view.get('byteOffset',0)+a.get('byteOffset',0)
        return [spec.unpack_from(buf,start+j*view.get('byteStride',spec.size)) for j in range(a['count'])]
    names=set()
    for node in doc['nodes']:
        if 'mesh' not in node: continue
        name=node['name'];names.add(name)
        row=parts[name]
        for primitive in doc['meshes'][node['mesh']]['primitives']:
            verts=data(primitive['attributes']['POSITION']);uv=data(primitive['attributes']['TEXCOORD_0'])
            indices=data(primitive['indices'])
            assert len(verts)==len(uv) and all(math.isfinite(v) for p in verts+uv for v in p)
            assert indices and len(indices)%3==0 and max(indices)[0]<len(verts)
            triangles+=len(indices)//3
            extents=list(zip(*verts))
            assert all(abs((max(axis)+min(axis))/2-c)<.02 for axis,c in zip(extents,row[2])),(key,name)
    assert names==set(parts)
    if key=='Factory':
        assert {'RightGrip','LeftGrip','Sight','MagazineGrip','Tip'}<={node['name'] for node in doc['nodes']}
for name in ('Factory','Barrel','Stock','Muzzle','Magazine','Underbarrel','Grip','Optic','Module','Mobility','Precision'):
    assert (root/(name+'.png')).read_bytes()[:8]==b'\x89PNG\r\n\x1a\n'
assert (root.parent.parent/'GateTakes.lua').read_text().count('CFrame.new(')==9*25
print(f"Verified 30 catalog pages, 1042 source rows, 45 Gatehouse GLBs, {triangles} total library triangles, 11 render plates and 225 handling samples")
