# Stable image for obsidian-web-mcp, replacing the runtime git clone that ran on
# every container start. A restart now depends on nothing but this image: no
# clone, no apt-get, no network. Build with:
#
#   docker build -t obsidian-web-mcp:0.2.0 "$DOCKER_DATA/workflow-mcps/obsidian-web-mcp"
#
# and pin that exact tag in docker-compose.yml. Never :latest - the point is
# that a restart cannot silently change the code.
FROM ghcr.io/astral-sh/uv:python3.14-bookworm-slim

WORKDIR /app
# README.md is not documentation here: pyproject points hatchling at it for
# package metadata, so the build fails without it.
COPY pyproject.toml uv.lock README.md ./
COPY src ./src

# --frozen fails rather than resolving if uv.lock and pyproject.toml disagree,
# so the image cannot quietly drift from the committed lockfile.
RUN uv sync --frozen --no-dev

# uid 1000 matches Obsidian and the vault's ownership, so anything written into
# the mounted vault lands with the right owner.
USER 1000:1000

# Call the venv's console script directly rather than `uv run`: uv would want a
# writable cache at runtime, and there is nothing left for it to resolve once the
# image is built. This also keeps uv out of the start path entirely.
ENTRYPOINT ["/app/.venv/bin/vault-mcp"]
