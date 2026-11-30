import json, os, glob, re, sys, subprocess, time
import xml.etree.ElementTree as ET

W = '/home/zhiping/.openclaw/workspace'
os.chdir(W)
sys.path.insert(0, W)

import importlib.util
spec = importlib.util.spec_from_file_location('pa', 'parse_arxiv_1107.py')
pa = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pa)

S = '1201'
UA = 'Mozilla/5.0 (X11; Linux x86_64) NightOps-Scout/1.0'

SETS = [('scout-raw/arxiv-csAI-full-%s.xml' % S, 'scout-raw/arxiv-csAI-full-parsed-%s.json' % S, 'cs.AI'),
        ('scout-raw/arxiv-csMA-full-%s.xml' % S, 'scout-raw/arxiv-csMA-full-parsed-%s.json' % S, 'cs.MA'),
        ('scout-raw/arxiv-mcp-full-%s.xml' % S, 'scout-raw/arxiv-mcp-full-parsed-%s.json' % S, 'MCP')]

parsed = {}
for src, dst, label in SETS:
    if not os.path.exists(src):
        print('MISSING', src)
        continue
    data = pa.parse(src)
    json.dump(data, open(dst, 'w'), ensure_ascii=False, indent=1)
    parsed[label] = data
    print(dst, len(data))

# ---- route 2: announcement listing pages -> ids ----
listing_ids = set()
for cat in ['cs.AI', 'cs.MA', 'cs.CL', 'cs.LG']:
    f = 'scout-raw/arxivlist-%s-%s.html' % (cat, S)
    if not os.path.exists(f):
        print('MISSING listing', cat)
        continue
    html = open(f, encoding='utf-8', errors='ignore').read()
    ids = set(re.findall(r'abs/(\d{4}\.\d{4,5})', html))
    print('listing', cat, len(ids))
    listing_ids |= ids

api_ids = set()
for label, data in parsed.items():
    for x in data:
        api_ids.add(x['id'].split('v')[0])

missing = sorted(listing_ids - api_ids)
print('listing total', len(listing_ids), 'api total', len(api_ids), 'missing from api', len(missing))

# ---- route 3: id_list recovery in batches of 50 (RESUMABLE + time-budgeted) ----
# 11-30 修正：原实现每次从 batch 0 重来、且单次 exec 超时会丢失进度；
# 现改为 JSONL 累积 + 读取已有进度续跑 + PREP_BUDGET_SEC 预算内优雅退出。
STORE = 'scout-raw/arxiv-recover-raw-%s.jsonl' % S
BUDGET = float(os.environ.get('PREP_BUDGET_SEC', '85'))
_t0 = time.time()

def _load_store():
    have = {}
    if os.path.exists(STORE):
        for line in open(STORE, encoding='utf-8'):
            line = line.strip()
            if not line:
                continue
            try:
                x = json.loads(line)
                if x.get('id'):
                    have[str(x['id']).split('v')[0]] = x
            except Exception:
                pass
    pf = 'scout-raw/arxiv-recover-parsed-%s.json' % S
    if os.path.exists(pf):
        try:
            for x in json.load(open(pf)):
                if x.get('id'):
                    have.setdefault(str(x['id']).split('v')[0], x)
        except Exception:
            pass
    return have

_have = _load_store()
recovered = list(_have.values())
todo = [i for i in missing if i not in _have]
batches = [todo[i:i + 100] for i in range(0, len(todo), 100)]
print('resume: have', len(_have), '| todo', len(todo), '| batches', len(batches))
_fh = open(STORE, 'a', encoding='utf-8')
for bi, b in enumerate(batches):
    if time.time() - _t0 > BUDGET:
        print('BUDGET STOP at batch', bi, '| elapsed %.0fs' % (time.time() - _t0))
        break
    url = 'https://export.arxiv.org/api/query?id_list=' + ','.join(b) + '&max_results=100'
    out = 'scout-raw/arxiv-recover-%s.xml' % S
    ok = False
    for attempt in range(3):
        r = subprocess.run(['curl', '-sSL', '--max-time', '60', '-A', UA, url, '-o', out], capture_output=True)
        if r.returncode == 0 and os.path.exists(out) and os.path.getsize(out) > 200:
            ok = True
            break
        time.sleep(4)
    if not ok:
        print('BATCH FAIL', bi)
        continue
    d = pa.parse(out)
    for x in d:
        _fh.write(json.dumps(x, ensure_ascii=False) + chr(10))
    _fh.flush()
    recovered.extend(d)
    print('batch', bi, 'requested', len(b), 'got', len(d), 'cum', len(recovered), flush=True)
    time.sleep(3)
_fh.close()
json.dump(recovered, open('scout-raw/arxiv-recover-parsed-%s.json' % S, 'w'), ensure_ascii=False, indent=1)

# ---- union ----
all_entries = {}
for label, data in parsed.items():
    for x in data:
        b = x['id'].split('v')[0]
        if b not in all_entries:
            y = dict(x)
            y['_set'] = label
            all_entries[b] = y
for x in recovered:
    b = x['id'].split('v')[0]
    if b not in all_entries:
        y = dict(x)
        y['_set'] = 'listing-recovery'
        all_entries[b] = y

print('union entries', len(all_entries))

# ---- prev ids: every historical parsed file (excluding this window) ----
prev_ids = set()
files = glob.glob('scout-raw/arxiv-*-parsed-*.json')
for pf in files:
    tag = pf.rsplit('-', 1)[-1].replace('.json', '')
    if tag == S:
        continue
    try:
        for x in json.load(open(pf)):
            prev_ids.add(x['id'].split('v')[0])
    except Exception:
        pass
print('prev historical ids', len(prev_ids), 'from', len(files) - 1, 'files')

new = []
for b, x in all_entries.items():
    if b not in prev_ids:
        x['id_base'] = b
        new.append(x)
new.sort(key=lambda x: x['published'], reverse=True)
print('NEW vs all-history:', len(new))
json.dump(new, open('scout-raw/arxiv-%s-newids-final.json' % S, 'w'), ensure_ascii=False, indent=1)

# window-over-window vs previous window (1129)
prev8 = set()
for pf in glob.glob('scout-raw/arxiv-*-parsed-1130.json'):
    try:
        for x in json.load(open(pf)):
            prev8.add(x['id'].split('v')[0])
    except Exception:
        pass
new8 = [x for x in new if x['id_base'] not in prev8]
print('NEW vs 1129-window only:', len(new8))
json.dump(new8, open('scout-raw/arxiv-%s-newids-vs1129.json' % S, 'w'), ensure_ascii=False, indent=1)

# published histogram
pubs = {}
for x in all_entries.values():
    pubs[x['published'][:10]] = pubs.get(x['published'][:10], 0) + 1
print('published histogram (top 15):', sorted(pubs.items(), reverse=True)[:15])
print('newest published:', max(x['published'] for x in all_entries.values()))

# theme-ish keyword quick tally over NEW entries
kws = {'agent-safety': ['safety', 'attack', 'injection', 'vulnerab', 'adversar', 'red team', 'red-team', 'guardrail',
                       'jailbreak', 'poison', 'exploit', 'malicious', 'security', 'harm', 'decept', 'privacy'],
       'memory': ['memory', 'memor', 'retriev', 'forget', 'episodic', 'persistent', 'context'],
       'eval-bench': ['bench', 'eval', 'metric', 'leaderboard'],
       'multi-agent': ['multi-agent', 'multi agent', 'subagent', 'delegat', 'orchestrat', 'collaborat'],
       'tool-use': ['tool use', 'tool-use', 'tool call', 'function call', 'mcp', 'model context protocol'],
       'planning': ['plan', 'workflow', 'agentic', 'trajectory', 'harness']}
tally = {}
for x in new:
    t = (x['title'] + ' ' + x['summary']).lower()
    for name, ks in kws.items():
        if any(k in t for k in ks):
            tally[name] = tally.get(name, 0) + 1
print('theme tally:', sorted(tally.items(), key=lambda kv: -kv[1]))
