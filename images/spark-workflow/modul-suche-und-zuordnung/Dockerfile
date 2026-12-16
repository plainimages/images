ARG BASE_IMAGE_DEV=python:3.13.14-slim-trixie
# Internal mirror of the ZendIS Python image.
ARG BASE_IMAGE=registry.opencode.de/oci-community/images/zendis/python3:3.13-minimal@sha256:93407f75b2de819d8b79e3f06a03a2f533570c1e7878595239d5cfe857b6fc92
ARG PATCH_IMAGE=ghcr.io/plainimages/python:3.13

FROM alpine/git AS src
ARG UPSTREAM_REPO
ARG UPSTREAM_TAG
ARG UPSTREAM_COMMIT
RUN git clone --depth 1 --branch "${UPSTREAM_TAG}" "${UPSTREAM_REPO}" /src \
 && test "$(git -C /src rev-parse HEAD)" = "${UPSTREAM_COMMIT}"

FROM ${PATCH_IMAGE} AS src-patched
COPY --from=src /src /src
COPY overrides.txt patch.py uv.lock /tmp/hardening/
RUN uv run --no-project --with tomlkit /tmp/hardening/patch.py /src/pyproject.toml /tmp/hardening/overrides.txt \
&& cp /tmp/hardening/uv.lock /src/uv.lock \
&& cd /src && uv lock

FROM ${BASE_IMAGE_DEV} AS builder

ENV DEBIAN_FRONTEND=noninteractive
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    apt-get update && apt-get install -y git curl gcc libpq-dev libgomp1

# Shared Python image build steps, see docker/python-build/README.md: stage the
# runtime libs the minimal final image omits and install the pinned uv.
COPY --from=src-patched /src/docker/python-build/ /opt/python-build/
RUN sh /opt/python-build/stage-runtime-libs.sh
RUN sh /opt/python-build/install-uv.sh

ENV UV_PROJECT_ENVIRONMENT=/app/.venv \
    UV_PYTHON=3.13 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_FROZEN=1

FROM builder AS deps

WORKDIR /src

COPY --from=src-patched /src/pyproject.toml /src/uv.lock ./

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --no-install-workspace --all-extras --no-dev --package modul-suche-und-zuordnung

COPY --from=src-patched /src/ .

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --all-extras --no-dev --inexact --package modul-suche-und-zuordnung

# Repoint the venv interpreter for the minimal final image and smoke-test the
# native dependencies.
# Runs before the tiktoken warm-up below, which invokes /app/.venv/bin/python.
RUN sh /opt/python-build/repoint-venv-python.sh tiktoken qdrant_client

RUN TIKTOKEN_CACHE_DIR=/app/.tiktoken_cache /app/.venv/bin/python -c "import tiktoken; tiktoken.get_encoding('cl100k_base')"

RUN groupadd -r appuser && useradd -r -g appuser -s /sbin/nologin appuser

FROM ${BASE_IMAGE} AS final

WORKDIR /src

ENV VIRTUAL_ENV=/app/.venv \
    PATH="/app/.venv/bin:$PATH" \
    SKIP_DOTENV=true \
    TIKTOKEN_CACHE_DIR=/app/.tiktoken_cache \
    PYTHONPATH="/src/05-modulcluster/modul-suche-und-zuordnung"

COPY --from=deps /etc/passwd /etc/passwd
COPY --from=deps /etc/group /etc/group

COPY --chown=appuser:appuser --from=deps /app/.venv /app/.venv
# Runtime libs staged in the builder (/usr/lib is on the loader path everywhere).
COPY --from=builder /extra-libs/ /usr/lib/
COPY --chown=appuser:appuser --from=deps /app/.tiktoken_cache /app/.tiktoken_cache
COPY --chown=appuser:appuser --from=src /src/ .

USER appuser

CMD ["python", "05-modulcluster/modul-suche-und-zuordnung/main.py"]
