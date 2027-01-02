"""Extract the supplied design reference from pdftotext -layout output."""
import json
from pathlib import Path
import re
import sys
root=Path(__file__).resolve().parent
catalog=[]
for page in Path(sys.argv[1]).read_text().split("\f")[3:33]:
    lines=page.strip().splitlines()
    family=lines[0].split(" / ")[0]
    name=next(line.strip() for line in lines[1:] if line.strip())
    header=next(i for i,line in enumerate(lines) if "ATTACHMENT" in line and "ADVANTAGES" in line)
    start,adv,dis=(lines[header].index(word) for word in ("ATTACHMENT","ADVANTAGES","DISADVANTAGES"))
    entries=[]
    for line in lines[header+1:]:
        if not line.strip(): continue
        if line.startswith(("DEADSHIFT /","Design note:")): break
        if line[:start].strip(): slot=line[:start].strip()
        entries.append(dict(slot=slot,name=line[start:adv].strip(),advantages=line[adv:dis].strip(),disadvantages=line[dis:].strip()))
    expected=int(re.search(r'(\d+) attachment options',page)[1])
    assert len(entries)==expected and all(all(e.values()) for e in entries),(name,len(entries),expected)
    catalog.append(dict(reference=name,family=family,entries=entries))
assert len(catalog)==30 and sum(len(w['entries']) for w in catalog)==1042
(root/'catalog.json').write_text(json.dumps(catalog,indent=2,ensure_ascii=False)+'\n')
