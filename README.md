<p align="center">
  <img src="assets/logo.png" alt="Claude Code Docker: a terracotta terminal-pixel whale with tiny rectangular eyes" width="200">
</p>

<h1 align="center">Claude Code Docker</h1>

Run Claude Code in Docker with Python, Node.js, and common development tools ready to use. Commands run inside the container; project edits appear on your machine. The container runs as a non-root user with your Ubuntu UID/GID.

## Quick start

You need [Docker Engine](https://docs.docker.com/engine/install/ubuntu/), Git, and a Claude Code account or supported API credentials. Run the scripts as your normal user with access to Docker.

```bash
git clone https://github.com/lucianoayres/claude-code-docker.git
cd claude-code-docker
./scripts/build.sh
./scripts/run.sh /absolute/path/to/your-project
```

Replace the path with an existing project directory. Sign in when Claude starts. If the browser cannot open or its localhost callback fails, open the displayed login URL on your machine and paste the returned code into the terminal.

Exit Claude normally. Run the same command again to restart the container with its saved login and settings.

## What's included

| Tools | Use |
| --- | --- |
| Claude Code | Coding agent, installed with Anthropic's native installer |
| Node.js 24, npm | JavaScript tooling |
| Python 3.11, pip, venv, uv/uvx | Python projects and environments |
| GCC/G++, Make, Python headers, pkg-config | Native package builds |
| Git, GitHub CLI, SSH client | Repositories, PRs, and remote access |
| ripgrep, jq, SQLite CLI | Search, JSON, and databases |
| curl, zip/unzip, xz | Downloads and archives |
| Playwright 1.66.0, Chromium | Browser testing, with system dependencies installed |

GitHub CLI and SSH need their own authentication. For project test suites, add `@playwright/test@1.66.0` to the project's dependencies to use the preinstalled Chromium. Other versions may require `npx playwright install chromium`. Firefox and WebKit are not preinstalled.

## Work on another project

Use a separate container name for each project:

```bash
CLAUDE_DOCKER_CONTAINER=claude-myapp ./scripts/run.sh /path/to/myapp
```

The selected directory is mounted at `/workspace`, not copied into the image. Omitting the path mounts your current directory, so running `./scripts/run.sh .` here exposes this repository, including this README. Changes to mounted files change your host files.

## Validate the setup

```bash
./scripts/test.sh
```

Tests check CLI startup, Python environments, npm installation, native compilation, JSON/SQLite/archive tools, headless Chromium, file ownership, and restart persistence. Temporary test containers are removed afterward. No Claude login is needed; authenticated model requests are not tested.

## Update the image

Rebuild after editing `Dockerfile.claude`. Existing containers keep their original image; use a new container name to start with the updated tools:

```bash
./scripts/build.sh
CLAUDE_DOCKER_CONTAINER=claude-myapp-v2 ./scripts/run.sh /path/to/myapp
```

New containers require sign-in. Login and settings live in each container's home directory and are lost when that container is deleted. Project files remain on the host. Mount only the project you intend Claude to access; the image does not include host credentials.

Defaults: image `claude-code-docker:local`, container `claude-code-docker`. Override them with `CLAUDE_DOCKER_IMAGE` and `CLAUDE_DOCKER_CONTAINER`.

References: [Claude Code](https://code.claude.com/docs/en/devcontainer), [uv in Docker](https://docs.astral.sh/uv/guides/integration/docker/), [Playwright in Docker](https://playwright.dev/docs/docker).
