#!/usr/bin/env bash
set -euo pipefail
project=$(realpath -- "${1:-$PWD}")
[[ -d "$project" ]] || { echo "Project directory does not exist: $project" >&2; exit 1; }
name=${CLAUDE_DOCKER_CONTAINER:-claude-code-docker}
image=${CLAUDE_DOCKER_IMAGE:-claude-code-docker:local}

if docker container inspect "$name" >/dev/null 2>&1; then
  mounted=$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/workspace"}}{{.Source}}{{end}}{{end}}' "$name")
  if [[ "$mounted" != "$project" ]]; then
    echo "Container $name mounts $mounted. Choose another CLAUDE_DOCKER_CONTAINER for $project." >&2
    exit 1
  fi
  if [[ $(docker inspect --format '{{.State.Running}}' "$name") == true ]]; then
    echo "Container $name is already running. Reconnect with: docker attach $name" >&2
    exit 1
  fi
  exec docker start -ai "$name"
fi

exec docker run -it --init --name "$name" \
  --mount "type=bind,source=$project,target=/workspace" "$image"
