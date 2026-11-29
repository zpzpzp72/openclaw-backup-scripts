#!/bin/bash
# NightOps-Scout raw collection for 2026-11-30 (window 11-29 -> 11-30)
# arXiv: listing pages (authoritative, show=2000) + API routes (auxiliary) + HN + RSS
cd /home/zhiping/.openclaw/workspace || exit 1
S=1130
UA="Mozilla/5.0 (X11; Linux x86_64) NightOps-Scout/1.0"

grab() { # $1=url $2=out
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

# --- route 2 (authoritative): announcement listing pages, show=2000 ---
for cat in cs.AI cs.LG cs.CL cs.MA; do
  grab "https://arxiv.org/list/$cat/recent?show=2000" scout-raw/arxivlist-$cat-$S.html
  sleep 3
done

# --- route 1 (auxiliary): arXiv API max_results=300 ---
grab "https://export.arxiv.org/api/query?search_query=cat:cs.AI&start=0&max_results=300&sortBy=submittedDate&sortOrder=descending" scout-raw/arxiv-csAI-full-$S.xml
sleep 3
grab "https://export.arxiv.org/api/query?search_query=cat:cs.MA&start=0&max_results=300&sortBy=submittedDate&sortOrder=descending" scout-raw/arxiv-csMA-full-$S.xml
sleep 3
grab "https://export.arxiv.org/api/query?search_query=all:%22model+context+protocol%22+OR+all:%22MCP+server%22+OR+all:%22tool+use%22+OR+all:%22multi-agent%22+OR+all:%22agent+memory%22&start=0&max_results=300&sortBy=submittedDate&sortOrder=descending" scout-raw/arxiv-mcp-full-$S.xml

# --- HN ---
grab "https://hacker-news.firebaseio.com/v0/topstories.json" scout-raw/hn-top-$S.json
python3 - <<'PY'
import json,urllib.request,time
ids=json.load(open('scout-raw/hn-top-1130.json'))[:30]
out=[];deadline=time.time()+150
for i in ids:
    if time.time()>deadline: break
    try:
        d=json.load(urllib.request.urlopen('https://hacker-news.firebaseio.com/v0/item/%s.json'%i,timeout=8))
        out.append(d); time.sleep(0.1)
    except Exception: pass
json.dump(out,open('scout-raw/hn-items-1130.json','w'),ensure_ascii=False)
print('hn items',len(out))
PY

# --- RSS ---
grab "https://openai.com/news/rss.xml" scout-raw/rss-openai-$S.xml
grab "https://the-decoder.com/feed/" scout-raw/rss-decoder-$S.xml
grab "https://blog.google/technology/ai/rss/" scout-raw/rss-gai-$S.xml
grab "https://www.anthropic.com/news" scout-raw/anthropic-news-$S.html
echo FETCH_DONE
