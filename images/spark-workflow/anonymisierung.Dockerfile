ARG INCLUDE_DEPENDENCIES=prod
ARG BASE_IMAGE_DEV=python:3.13-slim
ARG BASE_IMAGE=python:3.13-slim

FROM alpine/git AS src
ARG UPSTREAM_REPO
ARG UPSTREAM_TAG
ARG UPSTREAM_COMMIT
RUN git clone --depth 1 --branch "${UPSTREAM_TAG}" "${UPSTREAM_REPO}" /src \
 && test "$(git -C /src rev-parse HEAD)" = "${UPSTREAM_COMMIT}"

FROM ${BASE_IMAGE_DEV} AS builder

ENV DEBIAN_FRONTEND=noninteractive
# some apt packages usually needed in Python projects
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    apt-get update && apt-get install -y git curl gcc libpq-dev

# Upgrade pip to a specific version
RUN python -m pip install --upgrade pip==25.3

# install uv via pip
RUN pip install uv==0.9.6

# UV_PROJECT_ENVIRONMENT configures the environment for the uv project interface
# UV_PYTHON configures the python executable for the uv pip interface
ENV UV_PROJECT_ENVIRONMENT=/app/.venv \
    UV_PYTHON=3.13 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_FROZEN=1

FROM builder AS deps-prod

WORKDIR /src

COPY --from=src /src/pyproject.toml /src/uv.lock ./

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --no-install-workspace --all-extras --no-dev --package anonymisierung

FROM deps-prod AS deps-dev

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --no-install-workspace --only-group dev --inexact

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --no-install-workspace --all-extras --inexact --package anonymisierung -v

# -------------------------------------------------------------
FROM deps-${INCLUDE_DEPENDENCIES} AS selected-deps

WORKDIR /src

COPY --from=src /src/ .

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --all-extras --inexact --package anonymisierung

FROM ${BASE_IMAGE_DEV} AS ocr-tools

ENV DEBIAN_FRONTEND=noninteractive
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
    tesseract-ocr \
    tesseract-ocr-deu \
    ghostscript \
    poppler-utils \
    qpdf \
    && rm -rf /var/lib/apt/lists/*

FROM ${BASE_IMAGE} AS final

WORKDIR /src

ENV VIRTUAL_ENV=/app/.venv \
    PATH="/app/.venv/bin:/usr/local/bin:/usr/bin:/bin:$PATH" \
    SKIP_DOTENV=true

COPY --from=ocr-tools /usr/bin/gs /usr/bin/pdfinfo /usr/bin/pdftoppm /usr/bin/qpdf /usr/bin/tesseract /usr/bin/
COPY --from=ocr-tools /usr/lib /usr/lib
COPY --from=ocr-tools /usr/share /usr/share
COPY --from=ocr-tools /etc/fonts /etc/fonts
COPY --from=selected-deps /app/.venv /app/.venv
COPY --from=src /src/ .

CMD ["python", "05-modulcluster/modul-anonymisierung/main.py"]
