#!/usr/bin/env sh
set -eu

NAME="${1:-container-automation-lab}"

echo "== Container =="
docker ps -a --filter "name=${NAME}"

echo
echo "== Image / Config =="
docker inspect "$NAME" \
  --format 'Image={{.Config.Image}}
Status={{.State.Status}}
ExitCode={{.State.ExitCode}}
RestartCount={{.RestartCount}}'

echo
echo "== Processes =="
docker top "$NAME" || true

echo
echo "== Recent Logs =="
docker logs --tail 30 "$NAME" || true

echo
echo "== Resource Usage =="
docker stats --no-stream "$NAME" || true
