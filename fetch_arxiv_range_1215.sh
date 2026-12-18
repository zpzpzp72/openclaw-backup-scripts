#!/bin/bash
cd /home/zhiping/.openclaw/workspace || exit 1
UA="Mozilla/5.0 (X11; Linux x86_64) NightOps-Scout/1.0"
S=1215
RANGE='%5B202612020000+TO+202612152359%5D'
for cat in cs.AI cs.LG cs.CL cs.MA; do
  start=0
  while [ $start -lt 3000 ]; do
    out=scout-raw/arxrange-$cat-$S-$start.xml
    if [ -s "$out" ] && [ "$(wc -c < "$out")" -gt 500 ]; then start=$((start+300)); continue; fi
    ok=0
    for i in 1 2 3; do
      if curl -sSL --max-time 90 -A "$UA" "https://export.arxiv.org/api/query?search_query=cat:$cat+AND+submittedDate:$RANGE&start=$start&max_results=300&sortBy=submittedDate&sortOrder=descending" -o "$out" && [ -s "$out" ] && [ "$(wc -c < "$out")" -gt 500 ]; then ok=1; break; fi
      sleep 5
    done
    if [ $ok -eq 1 ]; then
      n=$(grep -c "<entry>" "$out")
      echo "OK $cat $start entries=$n bytes=$(wc -c < $out)"
      if [ "$n" -lt 300 ]; then break; fi
    else
      echo "FAIL $cat $start"
    fi
    start=$((start+300))
    sleep 3
  done
done
echo RANGE_DONE
