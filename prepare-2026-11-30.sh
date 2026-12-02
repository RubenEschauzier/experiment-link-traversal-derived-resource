#!/usr/bin/env bash
# SolidBench rerun of 2026-11-30, step 1 (engine :dev of 2026-11-30 12:08: hold-back off by default, short-3 fix):
# backs up the results of the run of 2026-11-25 to output-bak/ (symlinks resolved), clears the outputs, removes every
# Docker container and image (so that prepare pulls the newest :dev engine and server images), generates the
# combinations and prepares (no -f: the data is kept). Step 2 is `npm run jbr -- run`, after checking the images.
set -uo pipefail
cd "$(dirname "$0")"
source ~/.nvm/nvm.sh >/dev/null
cp -rL output output-bak || { echo "FAILED: backup"; exit 1; }
a=$(du -sbL output | cut -f1); b=$(du -sb output-bak | cut -f1)
echo "backup: output $a bytes, output-bak $b bytes"
[ "$a" -eq "$b" ] || { echo "FAILED: backup size differs"; exit 1; }
rm -rf output
for c in combinations/combination_*; do rm -rf "$c/output"; done
mkdir -p output && touch output/.keep
status() { echo "$(date "+%F %T") $*" | tee -a output/STATUS; }
clean() { sed "s/\x1b\[[0-9;]*m//g" "$1"; }
failed() { [ "$1" -ne 0 ] || clean "$2" | grep -q "Errored"; }
status "start (rerun of 2026-11-30; results of 2026-11-25 in output-bak/)"
docker rm -f $(docker ps -aq) > /dev/null 2>&1
docker rmi -f $(docker images -q) > /dev/null 2>&1
docker image prune -af > /dev/null 2>&1
status "removed all containers and images (left: $(docker images -q | wc -l))"
npx jbr generate-combinations > output/generate-combinations.log 2>&1 || { status "FAILED: generate-combinations"; exit 1; }
status "preparing (log: output/prepare.log)"
npm run jbr -- prepare > output/prepare.log 2>&1
failed $? output/prepare.log && { status "FAILED: prepare"; exit 1; }
status "prepared; images: $(docker images --format "{{.Repository}}:{{.Tag}} {{.ID}}" | grep rubeneschauzier | tr "\n" " ")"
echo PREPARE-DONE
