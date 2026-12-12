#!/usr/bin/env bash
set -euo pipefail
image=${CLAUDE_DOCKER_IMAGE:-claude-code-docker:local}
scripts=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
workspace=$(mktemp -d)
name="claude-code-docker-smoke-$(date +%s)-$$"
cleanup() {
  docker container rm -f "$name" >/dev/null 2>&1 || true
  rm -rf -- "$workspace"
}
trap cleanup EXIT

docker run --rm --entrypoint /bin/bash "$image" -euc \
  'test -z "$(ls -A /workspace)"'

docker run --init --name "$name" \
  --env EXPECT_UID="$(id -u)" --env EXPECT_GID="$(id -g)" \
  --mount "type=bind,source=$workspace,target=/workspace" \
  --mount "type=bind,source=$scripts,target=/opt/claude-smoke,readonly" \
  --entrypoint /bin/bash "$image" -euc '
    test "$(id -u)" = "$EXPECT_UID"
    test "$(id -g)" = "$EXPECT_GID"
    test "$(id -u)" != 0
    test "$PWD" = /workspace
    claude --version
    claude --help >/dev/null
    git --version
    rg --version | head -n 1
    python3 --version
    python3 -m pip --version
    python3 -m venv /tmp/smoke-venv
    /tmp/smoke-venv/bin/python -m pip --version
    /tmp/smoke-venv/bin/python -c "import sqlite3, ssl; assert 2 + 2 == 4"
    node --version
    npm --version
    bash /opt/claude-smoke/check-tools.sh
    node -e "if (Number(process.versions.node.split(\".\")[0]) !== 24) process.exit(1)"
    mkdir -p /tmp/smoke-npm/dependency /tmp/smoke-npm/app
    printf "%s\n" "{\"name\":\"smoke-dependency\",\"version\":\"1.0.0\",\"main\":\"index.js\"}" > /tmp/smoke-npm/dependency/package.json
    printf "%s\n" "module.exports = 42" > /tmp/smoke-npm/dependency/index.js
    printf "%s\n" "{\"name\":\"smoke-app\",\"version\":\"1.0.0\",\"private\":true}" > /tmp/smoke-npm/app/package.json
    (cd /tmp/smoke-npm/app && npm install --offline --no-audit --no-fund ../dependency && node -e "if (require(\"smoke-dependency\") !== 42) process.exit(1)")
    if test -f "$HOME/.claude-docker-smoke"; then
      test "$(cat /workspace/smoke.txt)" = first-run
      printf "restarted\n" > /workspace/smoke.txt
    else
      printf "persisted\n" > "$HOME/.claude-docker-smoke"
      printf "first-run\n" > /workspace/smoke.txt
    fi
  '
test "$(cat "$workspace/smoke.txt")" = first-run
test "$(stat -c %u "$workspace/smoke.txt")" = "$(id -u)"
docker start -a "$name"
test "$(docker inspect --format '{{.State.ExitCode}}' "$name")" = 0
test "$(cat "$workspace/smoke.txt")" = restarted
echo 'PASS: CLI startup, Python/Node, developer tools, headless Chromium, non-root UID/GID, workspace writes, host ownership, and container restart persistence.'
