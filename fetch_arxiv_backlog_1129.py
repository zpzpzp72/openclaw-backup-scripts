import json, os, subprocess, sys, time

W = '/home/zhiping/.openclaw/workspace'
os.chdir(W)
sys.path.insert(0, W)
import importlib.util
spec = importlib.util.spec_from_file_location('pa', 'parse_arxiv_1107.py')
pa = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pa)

S = '1129'
UA = 'Mozilla/5.0 (X11; Linux x86_64) NightOps-Scout/1.0'

ids = json.load(open('scout-raw/arxiv-1129-listing-union-ids.json'))
print('to fetch', len(ids))
out = 'scout-raw/arxiv-backlog-%s.xml' % S
allrows = []
B = 50
for i in range(0, len(ids), B):
    batch = ids[i:i + B]
    url = 'https://export.arxiv.org/api/query?id_list=' + ','.join(batch) + '&max_results=50'
    ok = False
    for attempt in range(3):
        r = subprocess.run(['curl', '-sSL', '--max-time', '60', '-A', UA, url, '-o', out],
                           capture_output=True)
        if r.returncode == 0 and os.path.exists(out) and os.path.getsize(out) > 200:
            ok = True
            break
        time.sleep(5)
    if not ok:
        print('BATCH FAIL', i, flush=True)
        continue
    d = pa.parse(out)
    allrows.extend(d)
    print('batch %d/%d requested %d got %d cumulative %d' % (i // B + 1, (len(ids) + B - 1) // B, len(batch), len(d), len(allrows)), flush=True)
    time.sleep(3)

json.dump(allrows, open('scout-raw/arxiv-backlog-parsed-%s.json' % S, 'w'), ensure_ascii=False, indent=1)
print('TOTAL fetched', len(allrows))
