#!/bin/bash
# Generic arXiv window collector.
# Usage: fetch_arxiv_window.sh <MMDD>            e.g. fetch_arxiv_window.sh 1218
# Writes scout-raw/arxivlist-<cat>-<MMDD>.html + scout-raw/arxiv-<cat>-full-<MMDD>.xml (API route)
#
# IMPORTANT (2026-12-18 lesson):
#  - The arXiv API "submittedDate" filter indexes by SUBMISSION timestamp, while the
#    announcement listing page indexes by ANNOUNCEMENT day. Papers announced on day D are
#    mostly submitted on D-1 (UTC ~18:59 = ET 14:00 cutoff), so querying submittedDate=D
#    returns 0 even when hundreds were announced that day.
#    => ALWAYS treat the listing page as authoritative for "what was announced",
#       and only use the API with a date of (announcement day - 1).
#  - id_list backfill must be batched at <=50 ids (larger -> "Request Line is too long").
cd /home/zhiping/.openclaw/workspace || exit 1
UA="Mozilla/5.0 (X11; Linux x86_64) NightOps-Scout/1.0"
S="$1"
if [ -z "$S" ]; then echo "usage: fetch_arxiv_window.sh <MMDD>" >&2; exit 2; fi
mkdir -p scout-raw

grab() { # $1=url $2=out
  # skip if a previous run already produced a complete-looking file
  if [ -s "$2" ] && [ "$(wc -c < "$2")" -gt 10000 ]; then
    echo "SKIP (exists) $(wc -c < "$2") $2"; return 0
  fi
  for i in 1 2 3; do
    if curl -sSL --max-time 120 -A "$UA" "$1" -o "$2" && [ -s "$2" ] && [ "$(wc -c < "$2")" -gt 200 ]; then
      echo "OK $(wc -c < "$2") $2"; return 0
    fi
    echo "  retry$i $2" >&2
    sleep 5
  done
  echo "FAIL $2" >&2
  return 1
}

# --- authoritative: announcement listing pages, show=2000 ---
for cat in cs.AI cs.LG cs.CL cs.MA; do
  grab "https://arxiv.org/list/$cat/recent?show=2000" "scout-raw/arxivlist-$cat-$S.html"
  sleep 3
done

# --- auxiliary: API route. Use a 2-day range ending at "yesterday":
#     the API newest published timestamp is always ~prev-day 18:59Z, so a single
#     "yesterday" query can come back empty in the first hours of the local day.
#     (proven pattern: fetch_1216.sh used [D-2 .. D-1]).
D1=$(date -d "-1 day" +%Y%m%d 2>/dev/null || date -v-1d +%Y%m%d)
D2=$(date -d "-2 day" +%Y%m%d 2>/dev/null || date -v-2d +%Y%m%d)
for cat in cs.AI cs.MA; do
  grab "https://export.arxiv.org/api/query?search_query=cat:$cat+AND+submittedDate:%5B${D2}0000+TO+${D1}2359%5D&start=0&max_results=300&sortBy=submittedDate&sortOrder=descending" "scout-raw/arxiv-$cat-full-$S.xml"
  sleep 3
done

echo "FETCH_WINDOW_DONE $S (listing pages authoritative; API range ${D2}..${D1})"

