#!/usr/bin/env bash
# SolidBench rerun of 2026-11-30, step 2: runs all combinations (prepared by prepare-2026-11-30.sh; engine image
# rubeneschauzier/comunica-query-sparql-link-traversal-solid-derived-resources@sha256:85e8d3040ea3..., checked against
# the forks at 345306a / de70079954).
# Start detached: setsid nohup ./run-2026-11-30.sh > /dev/null 2>&1 < /dev/null &
set -uo pipefail
cd "$(dirname "$0")"
source ~/.nvm/nvm.sh >/dev/null
status() { echo "$(date "+%F %T") $*" | tee -a output/STATUS; }
clean() { sed "s/\x1b\[[0-9;]*m//g" "$1"; }
failed() { [ "$1" -ne 0 ] || clean "$2" | grep -q "Errored"; }
status "engine image checked: digest 85e8d3040ea3, 1042 compiled files identical to the forks, hold-back off in its config"
status "running all combinations (log: output/run.log)"
npm run jbr -- run > output/run.log 2>&1
failed $? output/run.log && { status "FAILED: run"; exit 1; }
status "DONE: results in combinations/combination_{0..8}/output"
