#!/usr/bin/env python3
"""Verify arXiv announcement coverage for a window.
Usage: verify_arxiv_coverage.py <MMDD>          e.g. verify_arxiv_coverage.py 1218

Exits 0 only if every id announced on every announcement day visible in the
window's listing pages is present in the collector pool (target - pool == 0).
This is the executable form of the 'count is not consumption' rule: printing a
count proves nothing, set difference proves the data is actually in the pool.
"""
import json, glob, os, re, sys

W = '/home/zhiping/.openclaw/workspace'
os.chdir(W)

S = sys.argv[1] if len(sys.argv) > 1 else ''
if not S:
    print('usage: verify_arxiv_coverage.py <MMDD>'); sys.exit(2)

pool = set()
for f in glob.glob('scout-raw/arxiv-*.json'):
    try: d = json.load(open(f))
    except Exception: continue
    if not isinstance(d, list): continue
    for x in d:
        if isinstance(x, str): pool.add(x.split('v')[0])
        elif isinstance(x, dict) and 'id' in x:
            pool.add(str(x['id']).split('v')[0])
print('pool size:', len(pool))

total_missing = 0
days = {}
for cat in ['cs.AI', 'cs.LG', 'cs.CL', 'cs.MA']:
    f = 'scout-raw/arxivlist-%s-%s.html' % (cat, S)
    if not os.path.exists(f):
        print('LISTING MISSING', f, '-- run fetch_arxiv_window.sh %s first' % S)
        sys.exit(1)
    html = open(f, encoding='utf-8', errors='ignore').read()
    parts = re.split(r'<h3>(.*?)</h3>', html)
    for i in range(1, len(parts), 2):
        title = parts[i].strip()
        ids = set(re.findall(r'arXiv:(\d{4}\.\d{4,5})', parts[i+1]))
        if not ids: continue
        m = re.search(r'(\w{3}), (\d+) (\w{3}) (\d{4})', title)
        day = ('%s-%02d-%s' % (m.group(3), int(m.group(2)), m.group(4))) if m else title[:20]
        miss = len(ids - pool)
        days[day] = days.get(day, 0) + miss
        total_missing += miss

for d in sorted(days, key=lambda k: (len(k), k)):
    if days[d]: print('  %s  missing %d' % (d, days[d]))
print('TOTAL MISSING across visible announcement days:', total_missing)
if total_missing:
    print('FAIL -- coverage gap; run prep_arxiv_window.py %s and re-check' % S)
    sys.exit(1)
print('PASS -- all announced ids present in pool')
