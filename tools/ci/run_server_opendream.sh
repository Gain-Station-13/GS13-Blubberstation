#!/bin/bash
set -euo pipefail

MAP=$1
MAP_CONFIG=${2:-""}
OPENDREAM_DIR=${OPENDREAM_DIR:-"$HOME/OpenDream"}

echo Testing $MAP on OpenDream

mkdir -p config
mkdir -p data

#test config
cp tools/ci/ci_config.txt config/config.txt
if [ -n "$MAP_CONFIG" ]; then
    echo "$MAP_CONFIG" > config/maps.txt
fi

#set the map
cp _maps/$MAP.json data/next_map.json

rm -rf data/logs/ci

"$OPENDREAM_DIR/bin/Content.Server/OpenDreamServer" \
    --cvar opendream.json_path="$PWD/tgstation.json" \
    --cvar opendream.world_params="log-directory=ci" \
    --cvar auth.mode=2 \
    --cvar status.enabled=false

cat data/logs/ci/clean_run.lk
