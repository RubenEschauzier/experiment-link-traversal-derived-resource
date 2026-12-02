#!/usr/bin/env bash
# SolidBench rerun (2026-11-25): removes every Docker image, so that prepare pulls the newest :dev engine and server
# images and rebuilds the client and server images on them; generates the combinations; prepares (no -f: the data of
# the earlier runs is kept); then runs all combinations.
# Start detached: setsid nohup ./run-2026-11-25.sh > output/run-2026-11-25.log 2>&1 < /dev/null &
# Progress: output/STATUS. Logs: output/generate-combinations.log, output/prepare.log, output/run.log.
set -uo pipefail
cd "$(dirname "$0")"
source ~/.nvm/nvm.sh >/dev/null
mkdir -p output
status() { echo "$(date '+%F %T') $*" | tee -a output/STATUS; }
clean() { sed 's/\x1b\[[0-9;]*m//g' "$1"; }
failed() { [ "$1" -ne 0 ] || clean "$2" | grep -q "Errored"; }

status "start (rerun of 2026-11-25)"
images=$(docker images --format '{{.Repository}}:{{.Tag}}' | grep -v ':<none>$')
docker rmi -f $images > /dev/null 2>&1
docker image prune -af > /dev/null 2>&1
status "removed images: $(echo $images) (left: $(docker images -q | wc -l))"

npx jbr generate-combinations > output/generate-combinations.log 2>&1 || { status "FAILED: generate-combinations"; exit 1; }
status "preparing (log: output/prepare.log)"
npm run jbr -- prepare > output/prepare.log 2>&1
failed $? output/prepare.log && { status "FAILED: prepare"; exit 1; }
status "images: $(docker images --format '{{.Repository}}:{{.Tag}} {{.ID}}' | grep rubeneschauzier | tr '\n' ' ')"
status "running all combinations (log: output/run.log)"
npm run jbr -- run > output/run.log 2>&1
failed $? output/run.log && { status "FAILED: run"; exit 1; }
status "DONE: results in combinations/combination_{0..8}/output"
