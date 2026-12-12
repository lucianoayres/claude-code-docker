#!/usr/bin/env bash
set -euo pipefail
image=${CLAUDE_DOCKER_IMAGE:-claude-code-docker:local}
workspace=$(mktemp -d)
name="claude-code-docker-smoke-$(date +%s)-$$"
cleanup() {
  docker container rm -f "$name" >/dev/null 2>&1 || true
  rm -rf -- "$workspace"
}
trap cleanup EXIT

docker run --init --name "$name" \
  --env EXPECT_UID="$(id -u)" --env EXPECT_GID="$(id -g)" \
  --mount "type=bind,source=$workspace,target=/workspace" \
  --entrypoint /bin/bash "$image" -euc '
    test "$(id -u)" = "$EXPECT_UID"
    test "$(id -g)" = "$EXPECT_GID"
    test "$(id -u)" != 0
    test "$PWD" = /workspace
    claude --version
    claude --help >/dev/null
    git --version
    rg --version | head -n 1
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
echo 'PASS: CLI startup, non-root UID/GID, workspace writes, host ownership, and container restart persistence.'
