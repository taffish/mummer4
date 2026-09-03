#!/bin/sh
set -eu

say() {
  printf '%s\n' "mummer4-smoke: $*" >&2
}

fail_with_log() {
  stage=$1
  status=$2
  log=$3
  say "stage=$stage exit=$status"
  if [ -f "$log" ]; then
    tail -n 160 "$log" >&2
  fi
  exit "$status"
}

run_logged() {
  stage=$1
  log=$2
  shift 2
  if "$@" >"$log" 2>&1; then
    :
  else
    status=$?
    fail_with_log "$stage" "$status" "$log"
  fi
}

run_identity() {
  say identity
  log=$(mktemp /tmp/taf-mummer4-version.XXXXXX)
  if nucmer -V >"$log" 2>&1; then
    :
  else
    status=$?
    fail_with_log nucmer-version "$status" "$log"
  fi
  if ! grep -Fx '4.0.1' "$log" >/dev/null; then
    fail_with_log nucmer-version-marker 1 "$log"
  fi
  rm -f "$log"
}

check_help() {
  stage=$1
  pattern=$2
  shift 2
  log=$(mktemp "/tmp/taf-mummer4-${stage}.XXXXXX")
  if "$@" >"$log" 2>&1; then
    :
  else
    status=$?
    fail_with_log "$stage" "$status" "$log"
  fi
  if ! grep -F "$pattern" "$log" >/dev/null; then
    fail_with_log "${stage}-marker" 1 "$log"
  fi
  rm -f "$log"
}

run_help() {
  say help
  check_help nucmer-help 'Usage: nucmer' nucmer --help
  check_help promer-help 'USAGE: promer' promer -h
  check_help dnadiff-help 'USAGE: dnadiff' dnadiff -h
  check_help delta-filter-help 'delta-filter' delta-filter -h
  check_help show-coords-help 'show-coords' show-coords -h
  check_help mummerplot-help 'USAGE: mummerplot' mummerplot -h
}

run_linkage() {
  say linkage
  for cmd in nucmer mummer delta-filter show-coords show-snps show-diff show-aligns show-tiling repeat-match mgaps annotate combineMUMs; do
    log=$(mktemp "/tmp/taf-mummer4-ldd-${cmd}.XXXXXX")
    ldd "$(command -v "$cmd")" >"$log" 2>&1 || true
    if grep -F 'not found' "$log" >/dev/null; then
      fail_with_log "ldd-${cmd}" 1 "$log"
    fi
    rm -f "$log"
  done
}

run_pipeline() {
  say pipeline
  tmp=$(mktemp -d /tmp/taf-mummer4-smoke.XXXXXX)
  cleanup() {
    rm -rf "$tmp"
  }
  trap cleanup EXIT HUP INT TERM
  cd "$tmp"

  printf '>ref\n' > ref.fa
  i=0
  while [ "$i" -lt 20 ]; do
    printf 'ACGTTGCAAGTCGATCGTACGATCGTAGCTAG' >> ref.fa
    i=$((i + 1))
  done
  printf '\n' >> ref.fa
  printf '>qry\n' > qry.fa
  i=0
  while [ "$i" -lt 20 ]; do
    printf 'ACGTTGCAAGTCGATCGTACGATCGTAGCTAG' >> qry.fa
    i=$((i + 1))
  done
  printf '\n' >> qry.fa

  run_logged nucmer nucmer.log nucmer -p smoke ref.fa qry.fa
  test -s smoke.delta

  if delta-filter -m smoke.delta > smoke.m.delta 2> delta-filter.log; then
    :
  else
    status=$?
    fail_with_log delta-filter "$status" delta-filter.log
  fi
  test -s smoke.m.delta

  if show-coords -T -H smoke.m.delta > smoke.coords 2> show-coords.log; then
    :
  else
    status=$?
    fail_with_log show-coords "$status" show-coords.log
  fi
  test -s smoke.coords

  if mummer -mum -b -c ref.fa qry.fa > smoke.mums 2> mummer.log; then
    :
  else
    status=$?
    fail_with_log mummer "$status" mummer.log
  fi
  test -s smoke.mums

  run_logged dnadiff dnadiff.log dnadiff -p diff ref.fa qry.fa
  test -s diff.report

  run_logged mummerplot mummerplot.log mummerplot -p plot -t png smoke.delta
  test -s plot.gp
  test -s plot.png
}

mode=${1:-all}
case "$mode" in
  identity)
    run_identity
    ;;
  help)
    run_help
    ;;
  linkage)
    run_linkage
    ;;
  pipeline)
    run_pipeline
    ;;
  buildtime)
    run_identity
    run_help
    run_pipeline
    ;;
  all)
    run_identity
    run_help
    run_linkage
    run_pipeline
    ;;
  *)
    say "unknown mode: $mode"
    exit 64
    ;;
esac
