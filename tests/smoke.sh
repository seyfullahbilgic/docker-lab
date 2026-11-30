#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
compose=(docker compose --project-name "dockerlab-test-$$")
export LAB_PORT=0
trap '"${compose[@]}" down -v --remove-orphans' EXIT
"${compose[@]}" up --build --wait
endpoint="http://$("${compose[@]}" port web 8080)"
test "$(curl -fsS "$endpoint/healthz")" = ok
test "$("${compose[@]}" exec -T web id -u)" = 10001
test "$(curl -fsS -X POST "$endpoint/increment")" = 1
test "$("${compose[@]}" run --rm client)" = 1
"${compose[@]}" up --force-recreate --wait web
endpoint="http://$("${compose[@]}" port web 8080)"
test "$(curl -fsS "$endpoint/")" = 1
echo 'Container health, non-root UID, service DNS and volume persistence passed'
