#!/bin/bash
cd /home/zhiping/.openclaw/workspace || exit 1
S=1130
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

# --- The Decoder: 7 new items, exact RSS links ---
grab "https://the-decoder.com/a-21-member-cryptography-panel-is-preparing-a-statement-as-signs-mount-that-ai-labs-cracked-a-theoretical-barrier/" dec-1130-crypto.html
grab "https://the-decoder.com/philosopher-thomas-nagel-calls-the-idea-of-ai-consciousness-just-ridiculous/" dec-1130-nagel.html
grab "https://the-decoder.com/anthropic-rejects-claims-that-claude-sabotages-coding-work-tied-to-ai-development/" dec-1130-sabotage.html
grab "https://the-decoder.com/some-shoppers-let-ai-agents-spend-more-than-10000-on-black-friday-stripe-data-shows/" dec-1130-stripe.html
grab "https://the-decoder.com/ais-22-minute-archive-find-has-historians-wondering-whether-their-math-moment-has-arrived/" dec-1130-history.html
grab "https://the-decoder.com/amateur-astronomers-use-openai-codex-to-spot-possible-new-exoplanets-in-old-nasa-data/" dec-1130-exoplanet.html
grab "https://the-decoder.com/new-study-casts-doubt-on-how-ai-companies-test-the-safety-systems-meant-to-keep-their-agents-in-check/" dec-1130-safetytest.html
echo DEC_DONE
