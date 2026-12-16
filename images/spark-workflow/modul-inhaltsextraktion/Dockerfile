ARG BASE_IMAGE_DEV=ghcr.io/plainimages/python:3.13
ARG BASE_IMAGE=ghcr.io/plainimages/python:3.13

FROM alpine/git AS src
ARG UPSTREAM_REPO
ARG UPSTREAM_TAG
ARG UPSTREAM_COMMIT
RUN git clone --depth 1 --branch "${UPSTREAM_TAG}" "${UPSTREAM_REPO}" /src \
 && test "$(git -C /src rev-parse HEAD)" = "${UPSTREAM_COMMIT}"

# Apply overrides.txt to upstream's root pyproject.toml and swap in our uv.lock.
# `uv lock --check` fails the build if uv.lock was not regenerated (./lock.sh)
# after overrides.txt or the upstream commit changed.
FROM ${BASE_IMAGE_DEV} AS patched
COPY --from=src /src /src
COPY overrides.txt patch.py uv.lock /tmp/hardening/
RUN uv run --no-project --with tomlkit /tmp/hardening/patch.py /src/pyproject.toml /tmp/hardening/overrides.txt \
 && cp /tmp/hardening/uv.lock /src/uv.lock \
 && cd /src && uv lock --check

FROM ${BASE_IMAGE_DEV} AS deps

ENV UV_PROJECT_ENVIRONMENT=/app/.venv \
    UV_PYTHON=3.13 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_FROZEN=1

WORKDIR /src
COPY --from=patched /src/pyproject.toml /src/uv.lock ./

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --no-install-workspace --all-extras --no-dev --package 2-inhaltsextraktion-und-suche

COPY --from=patched /src/ .

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --all-extras --no-dev --inexact --package 2-inhaltsextraktion-und-suche

FROM ${BASE_IMAGE} AS final

WORKDIR /src

# Model caches live at fixed paths, not under $HOME or /tmp: the pod may run as a
# different uid (HOME is then not /root) or mount an emptyDir over /tmp, and the
# container has no access to huggingface.co at runtime.
ENV VIRTUAL_ENV=/app/.venv \
    PATH="/app/.venv/bin:$PATH" \
    SKIP_DOTENV=true \
    HF_HOME=/opt/cache/huggingface \
    TIKTOKEN_CACHE_DIR=/opt/cache/tiktoken

COPY --from=deps /app/.venv /app/.venv
# pre-cache tiktoken encoding and tokenizers (must match src/config.py in upstream)
RUN ["python", "-c", "import tiktoken; tiktoken.get_encoding('cl100k_base')"]
RUN ["python", "-c", "from transformers import AutoTokenizer; AutoTokenizer.from_pretrained('protectai/deberta-v3-base-prompt-injection-v2', revision='e6535ca4ce3ba852083e75ec585d7c8aeb4be4c5')"]
RUN ["python", "-c", "from transformers import AutoTokenizer; AutoTokenizer.from_pretrained('openai/gpt-oss-120b', revision='8c0580383cb1e6a9157669336ade6797a024cd9a')"]
RUN ["chmod", "-R", "a+rX", "/opt/cache"]
COPY --from=patched /src/ .
ENV HF_HUB_OFFLINE=1 \
    TRANSFORMERS_OFFLINE=1
CMD ["python", "05-modulcluster/modul-inhaltsextraktion/main.py"]

---
ARG BASE_IMAGE_DEV=python:3.13.14-slim-trixie
# Internal mirror of the ZendIS Python image.
ARG BASE_IMAGE=registry.opencode.de/oci-community/images/zendis/python3:3.13-minimal@sha256:93407f75b2de819d8b79e3f06a03a2f533570c1e7878595239d5cfe857b6fc92

FROM ${BASE_IMAGE_DEV} AS builder

ENV DEBIAN_FRONTEND=noninteractive
# apt packages needed for Python projects
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    apt-get update && apt-get install -y --no-install-recommends \
        git \
        curl \
        gcc \
        libpq-dev \
        tzdata \
        libgomp1 && \
    ln -fs /usr/share/zoneinfo/Europe/Berlin /etc/localtime && \
    dpkg-reconfigure -f noninteractive tzdata && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Shared Python image build steps, see docker/python-build/README.md: stage the
# runtime libs the minimal final image omits and install the pinned uv.
COPY docker/python-build/ /opt/python-build/
RUN sh /opt/python-build/stage-runtime-libs.sh
RUN sh /opt/python-build/install-uv.sh

# UV_PROJECT_ENVIRONMENT configures the environment for the uv project interface
# UV_PYTHON configures the python executable for the uv pip interface
ENV UV_PROJECT_ENVIRONMENT=/app/.venv \
    UV_PYTHON=3.13 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_FROZEN=1

FROM builder AS deps

WORKDIR /src

COPY pyproject.toml uv.lock ./

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --no-install-workspace --all-extras --no-dev --package 2-inhaltsextraktion-und-suche

COPY . .

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --all-extras --no-dev --inexact --package 2-inhaltsextraktion-und-suche

# Repoint the venv interpreter for the minimal final image and smoke-test the
# native dependencies.
RUN sh /opt/python-build/repoint-venv-python.sh tiktoken cv2 transformers

FROM ${BASE_IMAGE} AS final

WORKDIR /src

ENV VIRTUAL_ENV=/app/.venv \
    PATH="/app/.venv/bin:$PATH" \
    SKIP_DOTENV=true

COPY --from=deps /app/.venv /app/.venv
# Runtime libs staged in the builder, needed BEFORE the model-precache RUN steps.
COPY --from=builder /extra-libs/ /usr/lib/
# pre-cache tiktoken encoding
RUN ["python", "-c", "import tiktoken; tiktoken.get_encoding('cl100k_base')"]
RUN ["python", "-c", "from transformers import AutoTokenizer; AutoTokenizer.from_pretrained('protectai/deberta-v3-base-prompt-injection-v2', revision='e6535ca4ce3ba852083e75ec585d7c8aeb4be4c5')"]
RUN ["python", "-c", "from transformers import AutoTokenizer; AutoTokenizer.from_pretrained('openai/gpt-oss-120b', revision='8c0580383cb1e6a9157669336ade6797a024cd9a')"]
COPY . .
ENV TRANSFORMERS_OFFLINE=1
CMD ["python", "05-modulcluster/modul-inhaltsextraktion/main.py"]
