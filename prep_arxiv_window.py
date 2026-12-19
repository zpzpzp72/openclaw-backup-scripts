# Generic window prep: build the arXiv new-id pool for a window.
# Usage: prep_arxiv_window.py <MMDD>            e.g. prep_arxiv_window.py 1218
#
# FIX (2026-12-18): the old prep_arxiv_<S>.py fetched the announcement listing pages but only
# PRINTED the id count -- it never ingested those ids into the pool. Since the API route is
# offset-limited (submittedDate vs announcement day) and max_results-capped, that silently dropped
# hundreds of announced papers. This version ingests listing-page ids properly, then backfills
# their metadata via the id_list API in batches of <=50 (larger -> 'Request Line is too long').
#
# Metadata is cached in scout-raw/arxiv-listing-meta-cache.json so re-runs do not re-download.
import json, os, glob, re, sys, subprocess
import importlib.util
import xml.etree.ElementTree as ET

W = '/home/zhiping/.openclaw/workspace'
os.chdir(W); sys.path.insert(0, W)
spec = importlib.util.spec_from_file_location('pa', 'parse_arxiv_1107.py')
pa = importlib.util.module_from_spec(spec); spec.loader.exec_module(pa)

S = sys.argv[1] if len(sys.argv) > 1 else ''
if not S:
    print('usage: prep_arxiv_window.py <MMDD>'); sys.exit(2)

CACHE = 'scout-raw/arxiv-listing-meta-cache.json'
cache = {}
if os.path.exists(CACHE):
    try: cache = json.load(open(CACHE))
    except Exception: cache = {}
print('cache entries', len(cache))

all_entries = {}
def ingest(path, label):
    if not os.path.exists(path): return 0
    try:
        data = pa.parse(path)
    except Exception as e:
        print('PARSE ERR', path, e); return 0
    n = 0
    for x in data:
        b = x['id'].split('v')[0]
        if b not in all_entries:
            y = dict(x); y['_set'] = label; all_entries[b] = y; n += 1
    print(path, len(data), 'new-union', n)
    return len(data)

# --- historical pool FIRST so we never fetch metadata for ids we already know ---
hist = set()
_files = glob.glob('scout-raw/arxiv-*-parsed-*.json') + glob.glob('scout-raw/arxiv-recover-parsed-*.json') + glob.glob('scout-raw/arxiv-*-newids-final.json')
for _f in _files:
    if ('-%s-newids-final.json' % S) in _f: continue
    _tag = _f.rsplit('-', 1)[-1].replace('.json', '')
    if _tag == S: continue
    try:
        for _x in json.load(open(_f)): hist.add(_x['id'].split('v')[0])
    except Exception: pass
print('hist', len(hist))

# 1) range-paged API + API aux
for f in sorted(glob.glob('scout-raw/arxrange-*-%s-*.xml' % S)):
    ingest(f, 'range:' + f.split('arxrange-')[1].split('-')[0])
for f in sorted(glob.glob('scout-raw/arxiv-*-full-%s.xml' % S)):
    ingest(f, 'api')

# 2) announcement listing pages -- actually INGESTED (was the silent-drop bug)
listing_ids = set()
for cat in ['cs.AI', 'cs.LG', 'cs.CL', 'cs.MA']:
    f = 'scout-raw/arxivlist-%s-%s.html' % (cat, S)
    if not os.path.exists(f):
        print('listing MISSING', f, '-- run fetch_arxiv_window.sh %s first' % S); continue
    html = open(f, encoding='utf-8', errors='ignore').read()
    ids = set(re.findall(r'abs/(\d{4}\.\d{4,5})', html))
    print('listing', cat, len(ids))
    listing_ids |= ids

# 2b) satisfy from cache first
for i in listing_ids:
    b = i.split('v')[0]
    if b in all_entries or b in hist: continue
    c = cache.get(b)
    if c:
        all_entries[b] = dict(c)

missing = sorted(i for i in listing_ids if i not in all_entries and i not in hist)
print('listing ids needing metadata:', len(missing))

A = '{http://www.w3.org/2005/Atom}'
def entry_to_rec(e):
    def t(tag):
        n = e.find(A+tag)
        return ' '.join((n.text or '').split()) if n is not None else ''
    m = re.search(r'abs/([^v]+)v(\d+)', t('id'))
    if not m: return None
    b = m.group(1)
    return {
        'id': b + 'v' + m.group(2),
        'title': t('title'), 'summary': t('summary'), 'published': t('published'),
        'cats': [c.get('term') for c in e.findall(A+'category')],
        'authors': [(a.find(A+'name').text or '').strip() for a in e.findall(A+'author') if a.find(A+'name') is not None],
        'abs_url': 'https://arxiv.org/abs/' + b, '_set': 'listing',
    }

if missing:
    raw = '/tmp/prep-listing-%s.xml' % S
    open(raw, 'w').close()
    for i in range(0, len(missing), 50):
        chunk = missing[i:i+50]
        ids = ','.join(chunk)
        out = '/tmp/prep-chunk.xml'
        ok = False
        for _ in range(3):
            rc = subprocess.run(['curl', '-sSL', '--max-time', '90',
                'https://export.arxiv.org/api/query?id_list=%s&max_results=50' % ids,
                '-o', out], capture_output=True)
            if rc.returncode == 0 and os.path.getsize(out) > 500 and '<entry>' in open(out, encoding='utf-8', errors='ignore').read():
                ok = True; break
        if not ok:
            print('CHUNK FAIL', chunk[:3], '...'); continue
        open(raw, 'a').write(open(out, encoding='utf-8', errors='ignore').read())
        subprocess.run(['sleep', '3'])
    data = open(raw, encoding='utf-8', errors='ignore').read()
    docs = re.split(r'(?=<feed[^>]*xmlns="http://www.w3.org/2005/Atom")', data)
    got = 0
    for d in docs:
        if '<entry>' not in d: continue
        seg = d[d.index('<feed'):]; seg = seg[:seg.rindex('</feed>')+7]
        try: root = ET.fromstring(seg)
        except Exception: continue
        for e in root.findall(A+'entry'):
            rec = entry_to_rec(e)
            if not rec: continue
            b = rec['id'].split('v')[0]
            if b in all_entries: continue
            all_entries[b] = rec; got += 1
    print('listing metadata fetched:', got)

# 3) persist cache (so the next run skips these ids entirely)
for b, x in list(all_entries.items()):
    if x.get('_set') == 'listing' and b not in cache:
        c = dict(x); c.pop('id_base', None)
        cache[b] = c
try:
    json.dump(cache, open(CACHE, 'w'), ensure_ascii=False, indent=1)
    print('cache updated:', len(cache))
except Exception as e:
    print('CACHE WRITE ERR', e)

# 4) dedupe against history and emit
new = [x for b, x in all_entries.items() if b not in hist]
for x in new: x['id_base'] = x['id'].split('v')[0]
new.sort(key=lambda x: x['published'], reverse=True)
print('union', len(all_entries), 'hist', len(hist))
print('NEW', len(new))
json.dump(new, open('scout-raw/arxiv-%s-newids-final.json' % S, 'w'), ensure_ascii=False, indent=1)
pubs = {}
for x in all_entries.values():
    pubs[x['published'][:10]] = pubs.get(x['published'][:10], 0) + 1
print('pub range', (min(pubs), max(pubs)) if pubs else ('(none)', '(none)'))
print('top pub', sorted(pubs.items(), reverse=True)[:8] if pubs else [])
