#!/bin/bash
cd /home/zhiping/.openclaw/workspace
S=1129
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

# The Decoder (7 new)
grab "https://the-decoder.com/terence-tao-sees-ai-ushering-in-big-math-but-calls-major-tech-firms-proofs-toxic-waste/" dec-1129-tao.html
grab "https://the-decoder.com/uk-parliament-demands-unredacted-metr-safety-report-after-anthropic-redacts-most-of-the-evidence/" dec-1129-metr.html
grab "https://the-decoder.com/google-deepminds-humanitys-first-exam-shows-top-ai-models-still-fail-simple-everyday-tasks-under-repeated-runs/" dec-1129-hfe.html
grab "https://the-decoder.com/robotics-startup-embo-raises-110-million-in-seed-funding-to-build-world-model-ai-for-robots/" dec-1129-embo.html
grab "https://the-decoder.com/openai-countersues-apple-over-trade-secret-theft-and-alleged-coercion-of-shared-suppliers/" dec-1129-apple.html
grab "https://the-decoder.com/banned-nvidia-blackwell-chips-turn-up-in-a-shanghai-data-center-linked-to-alice-huang-bloomberg-reports/" dec-1129-blackwell.html
grab "https://the-decoder.com/three-studies-from-meta-and-ami-labs-back-yann-lecuns-bet-on-jepa-world-models-over-large-language-models/" dec-1129-jepa.html

# HN primary sources
grab "https://xinyadu.github.io/blog/claude-code-sabotage.html" hn-1129-claudesabotage.html
grab "https://github.com/convex/convex-backend-skill/issues/64" hn-1129-convexskill.html
grab "https://malspark.com/blog/malicious-gguf-models-hugging-face/" hn-1129-ggufmalware.html
grab "https://research.google/blog/supercharging-transformer-residual-connections/" hn-1129-deepcross.html
grab "https://www-cs-faculty.stanford.edu/~knuth/moratorium.html" hn-1129-knuth.html
grab "https://unkernel.dev" hn-1129-unkernel.html
grab "https://tabernet.es/" hn-1129-tabernetes.html
grab "https://github.com/p-e-w/heretic/issues/601" hn-1129-farewell.html
echo PAGES_DONE
