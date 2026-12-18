FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/*

# uv: Python + package manager
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

# Pre-create the workspace and .venv owned by the non-root user, so the
# compose named volume for .venv is writable
RUN mkdir -p /workspace/.venv && chown -R ubuntu:ubuntu /workspace

# Non-root user that ships with the ubuntu:24.04 image (uid 1000)
USER ubuntu
ENV UV_LINK_MODE=copy \
    UV_PYTHON_PREFERENCE=only-managed
RUN uv python install 3.13

WORKDIR /workspace
EXPOSE 8000
