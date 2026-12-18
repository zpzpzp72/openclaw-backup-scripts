import json, os, glob, re, sys
import importlib.util
W='/home/zhiping/.openclaw/workspace'; os.chdir(W); sys.path.insert(0,W)
spec=importlib.util.spec_from_file_location('pa','parse_arxiv_1107.py')
pa=importlib.util.module_from_spec(spec); spec.loader.exec_module(pa)
S='1216'

all_entries={}
def ingest(path, label):
    if not os.path.exists(path): return 0
    try:
        data=pa.parse(path)
    except Exception as e:
        print('PARSE ERR',path,e); return 0
    n=0
    for x in data:
        b=x['id'].split('v')[0]
        if b not in all_entries:
            y=dict(x); y['_set']=label; all_entries[b]=y; n+=1
    print(path,len(data),'new-union',n)
    return len(data)

# range paging (authoritative for 12-02 -> 12-15)
for f in sorted(glob.glob('scout-raw/arxrange-*-%s-*.xml'%S)):
    label=f.split('arxrange-')[1].split('-')[0]
    ingest(f,'range:'+label)
# listing pages
for cat in ['cs.AI','cs.MA','cs.CL','cs.LG']:
    f='scout-raw/arxivlist-%s-%s.html'%(cat,S)
    if os.path.exists(f):
        html=open(f,encoding='utf-8',errors='ignore').read()
        print('listing',cat,len(set(re.findall(r'abs/(\d{4}\.\d{4,5})',html))))
# API aux
for f in sorted(glob.glob('scout-raw/arxiv-*-full-%s.xml'%S)):
    ingest(f,'api')

hist=set()
files=glob.glob('scout-raw/arxiv-*-parsed-*.json')+glob.glob('scout-raw/arxiv-recover-parsed-*.json')+glob.glob('scout-raw/arxiv-*-newids-final.json')
for f in files:
    if ('-%s-newids-final.json'%S) in f: continue
    tag=f.rsplit('-',1)[-1].replace('.json','')
    if tag==S: continue
    try:
        for x in json.load(open(f)): hist.add(x['id'].split('v')[0])
    except Exception: pass
print('union',len(all_entries),'hist',len(hist))
new=[x for b,x in all_entries.items() if b not in hist]
for x in new: x['id_base']=x['id'].split('v')[0]
new.sort(key=lambda x:x['published'],reverse=True)
print('NEW',len(new))
json.dump(new,open('scout-raw/arxiv-%s-newids-final.json'%S,'w'),ensure_ascii=False,indent=1)
pubs={}
for x in all_entries.values():
    pubs[x['published'][:10]]=pubs.get(x['published'][:10],0)+1
print('pub range', min(pubs), max(pubs))
print('top pub', sorted(pubs.items(),reverse=True)[:8])
