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

## Coding agents, models and providers

The course compares two terminal coding agents. Both can be run from VS Code's integrated terminal.

| | Claude Code | OpenCode |
|---|---|---|
| Made by | Anthropic | Open source (opencode.ai) |
| Models | Anthropic's Claude models by default; can also use a local or other Anthropic-compatible endpoint such as Ollama | Many providers, including Anthropic, OpenAI and local Ollama models |
| Config | Environment variables and `--model` flag; settings files | `opencode.json` and agent files in `.opencode/agents/` |
| VS Code | Official extension (see below) plus the CLI in the terminal | Use the CLI in the integrated terminal |

### Claude Code

- Docs: [code.claude.com](https://code.claude.com/docs/en/vs-code)
- **VS Code:** install the **Claude Code** extension (`anthropic.claude-code`) from the [Marketplace](https://marketplace.visualstudio.com/items/anthropic.claude-code). It needs VS Code 1.94.0 or later. The extension bundles its own copy of Claude Code and gives you a chat panel.
- **Terminal:** to run `claude` in VS Code's integrated terminal, you also need the standalone CLI installed on the host.
- Sign in with your Anthropic account, or use a third-party provider such as Amazon Bedrock or Google Cloud. The docs describe the steps for each.
- Claude Code runs on the host, not in the Docker container, so it can reach the project files and the host's Ollama server.

### OpenCode

- Docs: [opencode.ai/docs/config](https://opencode.ai/docs/en/config/)
- Install it on the host and run `opencode` from the project folder, in VS Code's integrated terminal.
- Configuration lives in `opencode.json` (per project, or in `~/.config/opencode/opencode.json` for all projects). Each provider and its models are listed there.
- Run `/models` inside OpenCode to see which models it can use.
- This repo's `implementer` subagent is an OpenCode agent: [`.opencode/agents/implementer.md`](.opencode/agents/implementer.md). It is set to `model: ollama/qwen3.5:4b`, so it uses a model from the local Ollama provider. Its permissions limit it to editing and running the pytest command.

### Models and providers

A **model** does the reasoning; a **provider** is the service that serves it. Agent settings name a model as `provider/model`, for example `ollama/qwen3.5:4b`.

| Provider | Where models run | Used for |
|----------|------------------|----------|
| Anthropic | Cloud (Claude) | Default for Claude Code; planning and larger tasks |
| Ollama | Your machine (local server at `http://localhost:11434`) | Cheap, private, runs small models such as `qwen3.5:4b` |
| Ollama cloud | Ollama's cloud, with an API key | Larger models without local hardware |

**Ollama setup**

1. Install Ollama from [ollama.com](https://ollama.com) and start it.
2. Download a model: `ollama pull qwen3.5:4b`. Check the name and tag with `ollama list`.
3. Connect the agent to it:
   - **OpenCode:** add a provider block to `opencode.json` that uses the `@ai-sdk/openai-compatible` adapter with base URL `http://localhost:11434/v1`, and list the model names exactly as `ollama list` shows them. Docs: [docs.ollama.com/integrations/opencode](https://docs.ollama.com/integrations/opencode).
   - **Claude Code:** point it at Ollama's Anthropic-compatible API by setting `ANTHROPIC_BASE_URL=http://localhost:11434` and an `ANTHROPIC_AUTH_TOKEN` (any value, such as `ollama`), then start it with `--model`. Docs: [docs.ollama.com/integrations/claude-code](https://docs.ollama.com/integrations/claude-code). If the URL is set and does not respond correctly, Claude Code reports an error rather than falling back to the cloud.
4. Check the context length. Small local models lose track of tool calls when the context window is short. Raise it with `OLLAMA_CONTEXT_LENGTH` or `num_ctx`; guides suggest starting around 16k to 32k tokens. Sources disagree on the exact minimum, so test with your own model.

**Choosing a model**

- Use a small local model (Ollama) for simple, well-specified tasks. Judge the quality trade-off by checking the output.
- Use a larger model for planning and review.
- Smaller models handle long, messy context worse, so keep prompts short and specific.

### Using agents in VS Code

- **Claude Code:** the extension's panel handles chat and edits inside VS Code. Install the CLI too if you want `claude` in the terminal.
- **OpenCode and Ollama:** neither needs a VS Code extension. Open the integrated terminal (`` Ctrl+` ``), run `opencode` in the project folder, and it reads the files in the workspace. Ollama runs as its own background server; VS Code does not need to know about it.
- Always run the project's Python through the Docker container, even when an agent runs on the host.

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
