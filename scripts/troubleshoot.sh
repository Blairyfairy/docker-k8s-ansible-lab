#!/usr/bin/env sh
set -eu

NAME="lab-intentional-failure"

echo "Creating an intentionally failing container..."
docker rm -f "$NAME" >/dev/null 2>&1 || true
docker run --name "$NAME" alpine:3.20 sh -c 'echo "startup: beginning"; echo "startup: simulated failure" >&2; exit 42' || true

echo
echo "== 1. State =="
docker ps -a --filter "name=${NAME}"

echo
echo "== 2. Logs =="
docker logs "$NAME" || true

echo
echo "== 3. Process inspection =="
docker top "$NAME" || true

echo
echo "== 4. Full state summary =="
docker inspect "$NAME" --format \
'status={{.State.Status}} exit_code={{.State.ExitCode}} error={{.State.Error}} started={{.State.StartedAt}} finished={{.State.FinishedAt}}'

echo
echo "== 5. Cleanup =="
docker rm "$NAME" >/dev/null
echo "Troubleshooting exercise complete."
