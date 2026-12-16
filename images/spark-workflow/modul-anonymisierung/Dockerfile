
ARG INCLUDE_DEPENDENCIES=prod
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

FROM ${BASE_IMAGE_DEV} AS builder

# UV_PROJECT_ENVIRONMENT configures the environment for the uv project interface
# UV_PYTHON configures the python executable for the uv pip interface
ENV UV_PROJECT_ENVIRONMENT=/app/.venv \
    UV_PYTHON=3.13 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_FROZEN=1

FROM builder AS deps-prod

WORKDIR /src

COPY --from=patched /src/pyproject.toml /src/uv.lock ./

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
COPY --from=patched /src/ .

RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --all-extras --inexact --package anonymisierung

FROM ${BASE_IMAGE_DEV} AS ocr-tools

RUN apk update && apk add --no-cache \
    tesseract \
    tesseract-deu \
    ghostscript \
    poppler-utils \
    qpdf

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
COPY --from=patched /src/ .

CMD ["python", "05-modulcluster/modul-anonymisierung/main.py"]
