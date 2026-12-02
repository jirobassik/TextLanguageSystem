# syntax=docker/dockerfile:1.3-labs
FROM python:3.15-slim-trixie
LABEL authors="puzer"

RUN <<EOF
apt-get -y update
apt-get -y --no-install-recommends install libmagic1
EOF

WORKDIR /app

# Download UV
COPY --from=ghcr.io/astral-sh/uv:0.13.12@sha256:aa68833df3c4719948a57565dc7e2e7c536acd1dd63145ebc4ffbfb721c82116 /uv /uvx /bin/

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PYTHONOPTIMIZE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never \
    UV_COMPILE_BYTECODE=1 \
    UV_NO_DEV=1 \
    UV_TOOL_BIN_DIR=/usr/local/bin

COPY pyproject.toml uv.lock ./

RUN --mount=type=cache,target=/root/.cache/uv  <<EOF
uv sync \
--locked \
--no-install-project \
EOF

COPY . /app

RUN uv sync --locked

RUN <<EOF
uv run --no-sync -m textblob.download_corpora
uv run --no-sync -m spacy download en_core_web_sm
uv run --no-sync -m spacy download ru_core_news_sm
EOF

# Place executables in the environment at the front of the path
ENV PATH="/app/.venv/bin:$PATH"

# Reset the entrypoint, don't invoke `uv`
ENTRYPOINT []

CMD ["bash"]