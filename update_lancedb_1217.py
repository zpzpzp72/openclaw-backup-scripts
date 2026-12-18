
import json, collections, lancedb

DB = '/home/zhiping/.openclaw/memory/lancedb-pro'
db = lancedb.connect(DB)
tbl = db.open_table('nightly-scout')
before = tbl.count_rows()
existing = set(tbl.to_pandas()['id'].tolist())

def ingest(rows_file, date):
    rows = json.load(open(rows_file))
    new = []
    for r in rows:
        if r[0] in existing:
            continue
        new.append({'id': r[0], 'date': date, 'category': r[1], 'title': r[2],
                    'arxiv_id': r[3], 'summary': r[4], 'relevance': r[5], 'tags': list(r[6])})
    if new:
        tbl.add(new)
    return len(new)

a = ingest('/home/zhiping/.openclaw/workspace/rows_1216.json', '2026-12-16')
b = ingest('/home/zhiping/.openclaw/workspace/rows_1217.json', '2026-12-17')

df = tbl.to_pandas()
after = tbl.count_rows()
print('before', before, '-> after', after, '| added 1216:', a, '1217:', b)
print('date counts tail:', df['date'].value_counts().head(6).to_dict())
for dt in ['2026-12-15','2026-12-16','2026-12-17']:
    sub = df[df['date']==dt]
    print(dt, len(sub), collections.Counter(sub['category']))
sample = df[df['date']=='2026-12-17'].iloc[0]
print('sample:', sample['id'], '|', sample['title'][:70], '|', sample['relevance'])
