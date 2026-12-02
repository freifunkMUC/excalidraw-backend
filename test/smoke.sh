#!/usr/bin/env bash
# Smoke test: the server starts, answers on / and :9090/metrics, and
# broadcasts between two socket.io clients. Usage: test/smoke.sh <image>
set -euo pipefail
img=${1:?image}
net=exc-smoke-$$
cleanup() { docker rm -f "$net-srv" >/dev/null 2>&1 || true; docker network rm "$net" >/dev/null 2>&1 || true; rm -rf "$dir"; }
dir=$(mktemp -d)
trap cleanup EXIT
docker network create --internal "$net" >/dev/null
docker run -d --name "$net-srv" --network "$net" --network-alias srv "$img" >/dev/null
# The client library is installed on the host: the test network has no internet.
(cd "$dir" && npm init -y >/dev/null && npm i --no-audit --no-fund socket.io-client@4.8 >/dev/null)
cp "$(dirname "$0")/client.js" "$dir/client.js"
sleep 3
docker run --rm --network "$net" -v "$dir":/app:ro -w /app node:22-slim node client.js
