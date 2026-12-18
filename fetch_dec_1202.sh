#!/bin/bash
cd /home/zhiping/.openclaw/workspace || exit 1
UA="Mozilla/5.0 (X11; Linux x86_64) NightOps-Scout/1.0"
grab() {
  for i in 1 2 3; do
    if curl -sSL --max-time 60 -A "$UA" "$1" -o "$2" && [ -s "$2" ] && [ "$(wc -c < "$2")" -gt 300 ]; then
      echo "OK $(wc -c < "$2") $2"; return 0
    fi
    echo "  retry$i $2" >&2; sleep 4
  done
  echo "FAIL $2" >&2; return 1
}
grab "https://the-decoder.com/openai-warns-an-ai-encryption-breakthrough-could-melt-the-internet-as-anthropics-models-find-a-theoretical-weakness/" scout-raw/dec-1202-crypto.html
grab "https://the-decoder.com/anthropic-reportedly-used-claude-to-find-a-potential-flaw-in-encryption-meant-to-withstand-future-quantum-computers/" scout-raw/dec-1202-crypto2.html
grab "https://the-decoder.com/openai-struggles-to-close-20-billion-funding-round-as-investors-balk-at-its-valuation-and-13-5-billion-loss/" scout-raw/dec-1202-funding.html
grab "https://the-decoder.com/nvidia-unveils-kyber-galaxy-to-put-72-rubin-gpus-on-solar-powered-spacex-satellites-while-lenders-balk-at-orbital-collateral/" scout-raw/dec-1202-kyber.html
grab "https://the-decoder.com/codex-gains-browser-and-desktop-control-letting-it-build-and-test-web-apps-autonomously/" scout-raw/dec-1202-codex.html
grab "https://the-decoder.com/spacexsi-absorbs-cursor-into-grok-build-retiring-the-brand-it-bought-for-60-billion-in-august/" scout-raw/dec-1202-cursor.html
grab "https://the-decoder.com/openai-would-rather-have-no-superintelligence-than-one-that-takes-control-from-humanity/" scout-raw/dec-1202-superintel.html
grab "https://the-decoder.com/gitex-global-turns-dubai-into-a-rare-venue-where-us-tech-giants-european-providers-and-chinese-rivals-still-overlap/" scout-raw/dec-1202-gitex.html
echo DEC_DONE
