#!/usr/bin/env bash
# Probe every file listed in a queue (tab-separated: name, url, member; # = comment), several at a
# time; output in data/stage2/probe/<name>.txt. Entries whose output exists are skipped, so the
# queue can simply grow. Usage: scripts/probe_batch.sh probes/queue.tsv
set -u
mkdir -p data/stage2/probe
one() {
  IFS=$'\t' read -r NAME URL MEMBER <<< "$1"
  out="data/stage2/probe/$NAME.txt"; [ -s "$out" ] && ! head -6 "$out" | grep -qE "^PROBE FAILED|<title>[45][0-9][0-9] |rate-limited" && return 0
  tmp=$(mktemp -d); f="$tmp/file"
  if [[ "$URL" == osf:* ]]; then
    R=$(python scripts/osf_url.py "$URL" 2>"$tmp/err") || { echo "PROBE FAILED: cannot resolve $URL: $(tail -1 "$tmp/err")" > "$out"; return 0; }
    URL="$R"
  fi
  curl -sL --retry 2 --connect-timeout 30 --speed-limit 1000 --speed-time 60 --max-time 600 -A "Mozilla/5.0 (X11; Linux x86_64) Chrome/124.0 Safari/537.36" -o "$f" "$URL"
  if [ ! -s "$f" ]; then echo "PROBE FAILED: nothing downloaded from $URL" > "$out"; return 0; fi
  if [ "${MEMBER:-}" = raw ]; then
    if [ "$(head -c 2 "$f")" = PK ]; then
      { echo "==== zip listing"; unzip -l "$f"
        unzip -Z1 "$f" | grep -iE '\.(r|rmd|qmd|py|txt|md|sps|m|jasp|ipynb)$' | while IFS= read -r m; do
          echo; echo "==== raw text: $m"; unzip -p "$f" "$m" | head -c 40000 | iconv -f utf-8 -t utf-8 -c; done; } > "$out"
    else { echo "==== raw text"; iconv -f utf-8 -t utf-8 -c "$f"; } > "$out"; fi
  else timeout 600 Rscript scripts/probe.R "$f" "${MEMBER:-}" > "$out" 2>&1 || true; fi
  head -c 60000 "$out" > "$tmp/o"; mv "$tmp/o" "$out"; rm -rf "$tmp"; echo "done $NAME"
}
export -f one
grep -vE '^[[:space:]]*(#|$)' "$1" | tr '\n' '\0' | xargs -0 -P 4 -I{} bash -c 'one "$1"' _ {}
