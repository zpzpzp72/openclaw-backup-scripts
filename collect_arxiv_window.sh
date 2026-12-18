#!/bin/bash
# One-command arXiv window collection + verification.
# Usage: collect_arxiv_window.sh <MMDD>            e.g. collect_arxiv_window.sh 1218
#
# Runs: fetch (listing pages authoritative + API aux) -> prep (ingest list ids +
# backfill metadata) -> verify (announced ids - pool == 0).
# Exit code is non-zero if the coverage check fails, so a NightOps run cannot
# silently report 'zero new papers' again.
cd /home/zhiping/.openclaw/workspace || exit 1
S="$1"
if [ -z "$S" ]; then echo "usage: collect_arxiv_window.sh <MMDD>" >&2; exit 2; fi

echo "=== [1/3] fetch $S ==="
bash fetch_arxiv_window.sh "$S" || { echo "FETCH FAILED" >&2; exit 1; }

echo "=== [2/3] prep $S ==="
python3 -u prep_arxiv_window.py "$S" || { echo "PREP FAILED" >&2; exit 1; }

echo "=== [3/3] verify $S ==="
python3 verify_arxiv_coverage.py "$S" || { echo "COVERAGE GAP -- do not report zero" >&2; exit 1; }
echo "COLLECT_OK $S"
