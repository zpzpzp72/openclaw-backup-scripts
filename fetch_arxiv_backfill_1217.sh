#!/bin/bash
# arXiv backfill: fetch metadata for ids announced on 2026-12-16/17 that are missing from the collector pool.
# Batches of <=50 ids per id_list request (larger triggers "Request Line is too long").
cd /home/zhiping/.openclaw/workspace || exit 1
UA="Mozilla/5.0 (X11; Linux x86_64) NightOps-Scout/1.0"
OUT=scout-raw/arxiv-backfill-1216-1217-parsed.json
: > /tmp/backfill_raw.xml
cat /tmp/miss_1216.txt /tmp/miss_1217.txt | sort -u > /tmp/miss_all.txt
TOTAL=$(wc -l < /tmp/miss_all.txt)
echo "total missing: $TOTAL"
split -l 40 /tmp/miss_all.txt /tmp/miss_batch_
for f in /tmp/miss_batch_*; do
  ids=$(tr '\n' ',' < "$f" | sed 's/,$//')
  ok=0
  for i in 1 2 3; do
    if curl -sSL --max-time 90 -A "$UA" "https://export.arxiv.org/api/query?id_list=$ids&max_results=50" -o /tmp/bf.xml && [ -s /tmp/bf.xml ] && grep -q "<entry>" /tmp/bf.xml; then
      cat /tmp/bf.xml >> /tmp/backfill_raw.xml
      echo "OK $(wc -c < /tmp/bf.xml)B $f"
      ok=1; break
    fi
    echo "  retry$i $f" >&2; sleep 5
  done
  [ $ok -eq 0 ] && echo "FAIL $f" >&2
  sleep 3
done
echo BACKFILL_DONE
