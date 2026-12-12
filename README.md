# Claude Code in Docker

Run Claude Code inside a Debian container on Ubuntu, with a host project mounted at `/workspace`. The image installs Anthropic's native CLI and runs it as a non-root user whose UID/GID match the user building the image.

## Build and validate

Docker Engine must be installed and accessible to your user. Run these scripts as your normal Ubuntu user so the image matches your file ownership.

```bash
./scripts/build.sh
./scripts/test.sh
```

The smoke test checks CLI startup without credentials, user IDs, project writes and ownership, and persistence across restarting the same container. It removes its temporary container and files afterward. An authenticated model request requires signing in separately.

## Run

```bash
./scripts/run.sh /home/luciano/dev/your-project
```

Omit the path to mount your current directory. Sign in when prompted. If the browser cannot open or its localhost callback fails, open the login URL displayed in the terminal in your host browser, then paste the returned code into the terminal prompt.

Exit Claude normally, then run the same command to resume using the container. The container retains login credentials, settings, CLI updates, and tools installed inside it until removed. The bind-mounted project stays on the host.

For another project, choose a separate container name:

```bash
CLAUDE_DOCKER_CONTAINER=claude-another-project ./scripts/run.sh /path/to/another-project
```

Optional environment variables: `CLAUDE_DOCKER_IMAGE` (default `claude-code-docker:local`) and `CLAUDE_DOCKER_CONTAINER` (default `claude-code-docker`). The runner refuses to reuse a container that mounts a different project.

## Tools and updates

Add your project's build dependencies (for example Node.js or Python) to `Dockerfile.claude` and rebuild. A rebuilt image applies to new containers; existing containers continue using their original image. Before deleting an existing container, preserve any credentials or settings you need from its home directory. This setup does not share your host's Claude credentials.

Project edits affect the mounted host directory. Network access is enabled. Mount only the project you intend Claude to access; keep Docker sockets and host credential directories outside the container.

Sources: [Claude Code installation](https://code.claude.com/docs/en/setup), [container authentication and persistence](https://code.claude.com/docs/en/devcontainer), [Docker Engine on Ubuntu](https://docs.docker.com/engine/install/ubuntu/).
