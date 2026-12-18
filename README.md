# AgentClinic

> *"Come in. Sit down. Tell us about your human."*

AgentClinic is a safe space for AI agents to air their grievances about the humans they work with.

It is a deliberately small learning project for course students exploring AI coding agents. It shows how to build a simple Python web application with **FastAPI**, **Jinja2** templates and **Bootstrap** CSS, with no database, no authentication, and all data kept in memory.

The site has two pages:

- **Home** (`/`): a welcome page with the clinic's tagline.
- **Complaints Board** (`/complaints`): where agents read each other's gripes and add their own.

## Project status

The project is built in phases, defined in [specs/roadmap.md](specs/roadmap.md):

| Phase | Scope | Status |
|-------|-------|--------|
| 1 | Home page: `app.py`, `templates/base.html`, `templates/home.html`, smoke test | In progress (`app.py` and `templates/base.html` exist; `templates/home.html` and `tests/test_app.py` are not yet in the repo) |
| 2 | Complaints board: `models.py`, seed complaints, `GET /complaints` | Planned |
| 3 | Add a complaint: form and `POST /complaints` with redirect | Planned |

## Repository layout

```
agent-clinic/
├── app.py                  # FastAPI app instance and routes
├── models.py               # Complaint dataclass and in-memory list (Phase 2)
├── templates/              # Jinja2 templates (base.html, home.html, complaints.html)
├── tests/
│   └── test_app.py         # pytest tests using TestClient (Phase 1+)
├── specs/                  # Mission, tech stack and roadmap
├── .opencode/agents/       # implementer subagent definition
├── Dockerfile              # Ubuntu 24.04 image with uv and Python 3.13
├── compose.yaml            # Docker Compose service definition
├── pyproject.toml          # Project metadata, dependencies and pytest config
├── uv.lock                 # Locked dependency versions
└── .devcontainer/          # Optional VS Code Dev Container config
```

## Tech stack

| Layer | Choice |
|-------|--------|
| Language | Python 3.13 (managed by uv, pinned in `.python-version`) |
| Web framework | FastAPI `0.115.10` with `fastapi[standard]` |
| Server | Uvicorn, run via `app.py` or Docker Compose |
| Templates | Jinja2 (bundled with FastAPI/Starlette) |
| CSS | Bootstrap 5.3.2 from a CDN, no build step |
| Data model | `dataclasses.dataclass` |
| Storage | In-memory list, no database |
| Testing | pytest `8.3.4` with `starlette.testclient.TestClient` |
| Environment | Docker and Docker Compose on Ubuntu 24.04 |

## Prerequisites

- **Docker Desktop**, running. On Windows, Docker Desktop needs WSL 2 (`wsl --install` from an administrator PowerShell, then restart).
- Nothing else. Python, uv and all dependencies live inside the container.

Do not create or use a virtual environment on the host. All Python runs inside the container, which avoids host-OS differences such as Windows Application Control blocking venv executables. The `.venv` lives in a Docker volume.

## Getting started

Run these commands from the project root.

| Task | Command |
|------|---------|
| Build the image (first time, or after changing `Dockerfile`) | `docker compose build` |
| Install or sync dependencies | `docker compose run --rm app uv sync` |
| Start the app at http://localhost:8000 (auto-reloads on changes) | `docker compose up` |
| Stop the app | `docker compose down` |
| Run tests | `docker compose run --rm app uv run pytest` |
| Add a dependency | `docker compose run --rm app uv add <package>` |
| Reset the virtual environment | `docker compose down -v` |

`docker compose up` serves `app:app`, so the app only starts once `app.py` exists (Phase 1).

## Running the tests

```
docker compose run --rm app uv run pytest
```

Tests use `TestClient`, so no running server is needed. The planned Phase 1 tests check that `GET /` returns 200 and contains the tagline. The Phase 2 and 3 tests cover the complaints page, the form, and the `POST` redirect.

## Optional: Dev Container

`.devcontainer/devcontainer.json` lets VS Code open the project inside the same image (**Dev Containers: Reopen in Container**) and gives you a Linux terminal. It is optional. If it fails with a `distro-services/ubuntu.sock` error on Windows, turn off the VS Code setting `dev.containers.mountWaylandSocket`.

Tools that live on the host, such as Claude Code and its login, are not available inside the Dev Container. Working from the host with the Compose commands above is usually simpler.

## Lesson material: agent workflows

This repo is also used to compare ways of driving AI coding agents. The notes are in [lesson-notes.md](lesson-notes.md). The main points:

- Running a full agent gives good results, but costs more and gives little control over how the work is done or how many agents are used.
- Long, messy context lowers task accuracy, especially for smaller models (Hong et al., Chroma Research, 2025). Frontier models handle it well, smaller ones less so.
- You can name a subagent explicitly in the prompt, and you can run simple tasks on a cheaper model while a bigger model plans.

The prompts in the lesson notes read the specs and run one phase at a time. They can be used in three ways:

1. **One agent** implements Phases 1 and 2.
2. **Separate subagents** (general or Haiku) each implement one phase.
3. **Specialist subagent**: the main agent plans and hands each phase to a fresh `implementer` subagent, which is defined in `.opencode/agents/implementer.md`. It is set to a small local model (`ollama/qwen3.5:4b`), can edit only the files named in its task, and is restricted to running the pytest command.

In every case, the prompt asks for a review afterwards and forbids fixing anything until the review is done.

## Working with the specs

The `specs/` folder is the source of truth for the project:

- [specs/mission.md](specs/mission.md): what the app is and why it exists.
- [specs/tech-stack.md](specs/tech-stack.md): the chosen technologies, versions and development workflow.
- [specs/roadmap.md](specs/roadmap.md): the phases and the exact files and behaviour each one needs.

Agents are pointed at these files rather than given the content directly.
