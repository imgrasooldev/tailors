import json, os, re, sys, importlib
import lib
for m in ['m_measure','m_basics','m_draft','m_tech','m_tech2','m_garments','m_fit']:
    importlib.import_module(m)
CAP=lib.CAP; ART=lib.OUT; G='T:/apps/tailorbook/assets/guide/'
files=set(os.listdir(ART))
def fname(l,n): return f'lesson-{l}.svg' if n==0 else f'step-{l}-{n}.svg'
problems=[]
for (l,n) in CAP:
    if fname(l,n) not in files: problems.append(('caption without file',l,n))
for f in files:
    m=re.match(r'(lesson|step)-(.+?)(?:-(\d+))?\.svg$',f)
    if not m or f.startswith(('flat-','dict-','measure-')): continue
    if m.group(1)=='lesson': key=(f[7:-4],0)
    else:
        mm=re.match(r'step-(.+)-(\d+)\.svg$',f); key=(mm.group(1),int(mm.group(2)))
    if key not in CAP and 'r="11" fill="#B8873B"' in open(os.path.join(ART,f),encoding='utf-8').read():
        problems.append(('badges but no caption',f))
docs={}
for lang,idx in (('en',0),('ur',1)):
    fn=G+f'guide_{lang}.json'
    raw=open(fn,'rb').read(); d=json.loads(raw.decode('utf-8'))
    ids_before=[(l['id'],len(l['steps'])) for l in d['lessons']]
    lids={l['id'] for l in d['lessons']}
    for (l,n) in CAP:
        if l not in lids: problems.append(('unknown lesson',l))
    for l in d['lessons']:
        l.pop('coverCaption',None)
        for s in l['steps']: s.pop('imageCaption',None)
        if (l['id'],0) in CAP and fname(l['id'],0) in files: l['coverCaption']=CAP[(l['id'],0)][idx]
        for i,s in enumerate(l['steps'],1):
            if (l['id'],i) in CAP and fname(l['id'],i) in files: s['imageCaption']=CAP[(l['id'],i)][idx]
        for (ll,n) in CAP:
            if ll==l['id'] and n>len(l['steps']): problems.append(('step index out of range',ll,n))
    assert ids_before==[(l['id'],len(l['steps'])) for l in d['lessons']]
    out=json.dumps(d,indent=2,ensure_ascii=False).replace('\n','\r\n')
    docs[fn]=out
print('problems:',sorted(set(map(str,problems))))
if '--write' in sys.argv and not problems:
    for fn,out in docs.items(): open(fn,'wb').write(out.encode('utf-8'))
    print('written')
covers=[k for k in CAP if k[1]==0]; steps=[k for k in CAP if k[1]>0]
print('covers',len(covers),'steps',len(steps))
from collections import defaultdict
dd=defaultdict(list)
for l,n in sorted(steps): dd[l].append(n)
for l,v in dd.items(): print(l,v)
