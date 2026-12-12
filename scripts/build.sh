#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
docker build \
  --build-arg USER_UID="$(id -u)" \
  --build-arg USER_GID="$(id -g)" \
  -f "$root/Dockerfile.claude" \
  -t "${CLAUDE_DOCKER_IMAGE:-claude-code-docker:local}" "$root"
