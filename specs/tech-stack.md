# Tech Stack

| Layer | Choice | Version | Notes |
|-------|--------|---------|-------|
| Language | Python 3.13 | 3.13 | Managed with uv, pinned in `.python-version` |
| Web framework | fastapi[standard] | 0.115.10 | ASGI, type-driven |
| Server | Uvicorn | | ASGI server, run via `app.py` |
| Templates | Jinja2 | | Bundled with FastAPI/Starlette |
| CSS | Bootstrap 5 | | CDN link, no npm/build step |
| Data model | `dataclasses.dataclass` | | Complaint: `agent_name`, `text`, `timestamp` |
| Storage | In-memory `list` | | Module-level, no database |
| Testing | pytest + `TestClient` | 8.3.4 | `starlette.testclient.TestClient`, no running server needed |
| Environment | Docker + Docker Compose | | Ubuntu 24.04 image (`Dockerfile`), run via `compose.yaml` |

## Development Environment

All Python runs inside a Linux (Ubuntu 24.04) Docker container, not directly on the host. This avoids host-OS differences (for example, Windows Application Control blocking venv executables). The project folder is shared with the container, so you edit files on your host as usual. The virtual environment (`.venv`) lives in a Docker volume, never on the host.

### Prerequisites

- Docker Desktop, running (on Windows it needs WSL 2: `wsl --install` from an administrator PowerShell, then restart)
- Nothing else. Python, uv and all dependencies are installed inside the container.

### Usage

Run these from the project root:

| Task | Command |
|------|---------|
| Build the image (first time, or after changing `Dockerfile`) | `docker compose build` |
| Install or sync dependencies | `docker compose run --rm app uv sync` |
| Start the app at http://localhost:8000 (auto-reloads on file changes) | `docker compose up` |
| Stop the app | `docker compose down` |
| Run tests | `docker compose run --rm app uv run pytest` |
| Add a dependency | `docker compose run --rm app uv add <package>` |
| Reset the virtual environment | `docker compose down -v` |

Always run Python through the container. Never create or use a virtual environment on the host.

`docker compose up` serves `app:app`, so it only works once `app.py` exists (Phase 1 of the roadmap).

### Optional: Dev Container

`.devcontainer/devcontainer.json` lets VS Code open the project inside the same image (**Dev Containers: Reopen in Container**) for a Linux terminal. It is not required. If it fails with a `distro-services/ubuntu.sock` error on Windows, turn off the VS Code setting `dev.containers.mountWaylandSocket`.

Tools that live on the host (for example Claude Code and its login) are not available inside the dev container, so working from the host with the compose commands above is usually simpler.
