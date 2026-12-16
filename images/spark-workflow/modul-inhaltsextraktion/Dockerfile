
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
COPY --from=src-patched /src /src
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
