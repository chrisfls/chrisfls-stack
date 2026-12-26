#!/usr/bin/env bash
# Compare models at their thinking levels, on the benchmark scores and costs that the update-model-picks
# repository skill keeps, so that nobody counts them by hand.
#
# Usage: compare-models.sh [--scores FILE] "<pick>"
#   Lists each other pick that scores at least as high as <pick> on every benchmark both have, cheapest first.
# Usage: compare-models.sh [--scores FILE] "<pick>" "<other pick>"
#   Prints both side by side, one line per benchmark, then on how many the second is higher and cheaper.
# Usage: compare-models.sh [--scores FILE] --ladder "<model>" "<next larger model>" ...
#   Prints the ladder of those models, weakest first: each level is a rung, or is cut because another level beats
#   it for less money. Then prints the jumps: for each level of a model, the first level of the next one that
#   beats it, or a dash when the two models overlap there.
#
# To beat is to score at least as high on every benchmark both have, and higher on most. For less money is
# cheaper on most.
#
# A pick is a model and a thinking level as the file names them, such as "Opus 5.6 extra high". "cost" is the
# second pick's dollars per task as a share of the first's, as the geometric mean over the benchmarks.
# FILE holds "model,thinking,benchmark,score,dollars" lines, and defaults to
# .agents/skills/update-model-picks/scores.csv of this repository. Exits 2 for a pick the file does not have.
# Reads no environment variables.
set -euo pipefail

scores="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.agents/skills/update-model-picks/scores.csv"
if [[ "${1:-}" == --scores ]]; then
  scores="${2:?--scores needs a file}"
  shift 2
fi
if [[ "${1:-}" == --ladder ]]; then
  shift
  (($# >= 1)) || { echo 'compare-models: --ladder needs at least one model' >&2; exit 2; }
  for model in "$@"; do
    grep -q "^$model," "$scores" || { echo "compare-models: no model \"$model\" in $scores" >&2; exit 2; }
  done
  awk -F, -v models="$(IFS=,; echo "$*")" '
    BEGIN { nm = split(models, model, ","); nl = split("low,medium,high,extra high", level, ",") }
    /^#/ || $1 == "model" { next }
    { k = $1 " " $2; has[k] = 1; s[k, $3] = $4; c[k, $3] = $5; if (!($3 in b)) { b[$3] = 1; bench[++nb] = $3 } }
    # Whether x beats y, with the counts left in shared, higher and cheaper.
    function beats(x, y,   j, m, lower) {
      shared = higher = cheaper = lower = 0
      for (j = 1; j <= nb; j++) {
        m = bench[j]; if (!((x, m) in s) || !((y, m) in s)) continue
        shared++; higher += s[x, m] + 0 > s[y, m] + 0; lower += s[x, m] + 0 < s[y, m] + 0
        cheaper += c[x, m] + 0 < c[y, m] + 0
      }
      return shared && !lower && higher * 2 > shared
    }
    END {
      for (i = 1; i <= nm; i++) for (l = 1; l <= nl; l++) {
        y = model[i] " " level[l]; if (!(y in has)) continue
        cut = ""
        for (h = 1; h <= nm && cut == ""; h++) for (n = 1; n <= nl; n++) {
          x = model[h] " " level[n]; if (x == y || !(x in has)) continue
          if (beats(x, y) && cheaper * 2 > shared) {
            cut = x " beats it, higher on " higher " and cheaper on " cheaper " of " shared; break
          }
        }
        print (cut == "" ? "rung  " y : "cut   " y ": " cut)
      }
      for (i = 1; i < nm; i++) {
        line = "jump  " model[i] " to " model[i + 1] ":"; sep = " "
        for (l = 1; l <= nl; l++) {
          y = model[i] " " level[l]; if (!(y in has)) continue
          to = "-"
          for (n = 1; n <= nl; n++) {
            x = model[i + 1] " " level[n]
            if ((x in has) && beats(x, y)) { to = level[n]; break }
          }
          line = line sep level[l] " > " to; sep = ", "
        }
        print line
      }
    }' "$scores"
  exit
fi
if (($# < 1 || $# > 2)); then
  echo 'usage: compare-models.sh [--scores FILE] "<pick>" ["<other pick>"] | --ladder "<model>" ...' >&2
  exit 2
fi
[[ -r "$scores" ]] || { echo "compare-models: cannot read $scores" >&2; exit 2; }

for pick in "$@"; do
  if ! awk -F, -v p="$pick" '$1 " " $2 == p { found = 1 } END { exit !found }' "$scores"; then
    echo "compare-models: no \"$pick\" in $scores, which has:" >&2
    awk -F, '!/^#/ && $1 != "model" && !seen[$1 " " $2]++ { print "  " $1 " " $2 }' "$scores" >&2
    exit 2
  fi
done

if (($# == 2)); then
  awk -F, -v a="$1" -v b="$2" '
    /^#/ || $1 == "model" { next }
    { k = $1 " " $2 }
    k == a { sa[$3] = $4; ca[$3] = $5; order[++n] = $3 }
    k == b { sb[$3] = $4; cb[$3] = $5 }
    END {
      printf "%-22s %22s %22s\n", "benchmark", a, b
      for (i = 1; i <= n; i++) {
        m = order[i]
        if (!(m in sb)) { printf "%-22s only %s has it\n", m, a; continue }
        shared++
        printf "%-22s %12s %9s %12s %9s\n", m, sa[m], "$" ca[m], sb[m], "$" cb[m]
        higher += sb[m] + 0 > sa[m] + 0; level += sb[m] + 0 == sa[m] + 0
        cheaper += cb[m] + 0 < ca[m] + 0; same += cb[m] + 0 == ca[m] + 0
        ratio += log(cb[m] / ca[m])
      }
      if (!shared) { print "no benchmark in common"; exit }
      printf "%s: higher on %d of %d, level on %d; cheaper on %d, same cost on %d; cost %.2fx\n",
        b, higher, shared, level, cheaper, same, exp(ratio / shared)
    }' "$scores"
  exit
fi

list="$(awk -F, -v a="$1" '
  /^#/ || $1 == "model" { next }
  { k = $1 " " $2; if (!(k in seen)) { seen[k] = 1; keys[++n] = k } s[k, $3] = $4; c[k, $3] = $5 }
  k == a { bench[++nb] = $3 }
  END {
    for (i = 1; i <= n; i++) {
      k = keys[i]; if (k == a) continue
      shared = higher = cheaper = lower = 0; ratio = 0
      for (j = 1; j <= nb; j++) {
        m = bench[j]; if (!((k, m) in s)) continue
        shared++
        higher += s[k, m] + 0 > s[a, m] + 0; lower += s[k, m] + 0 < s[a, m] + 0
        cheaper += c[k, m] + 0 < c[a, m] + 0; ratio += log(c[k, m] / c[a, m])
      }
      if (shared && !lower)
        printf "%.2fx\t%s: higher on %d of %d%s; cheaper on %d\n",
          exp(ratio / shared), k, higher, shared, (higher < shared ? ", level on the rest" : ""), cheaper
    }
  }' "$scores")"
if [[ -n "$list" ]]; then
  sort -n <<<"$list"
else
  echo "nothing scores at least as high as $1 on every benchmark"
fi
