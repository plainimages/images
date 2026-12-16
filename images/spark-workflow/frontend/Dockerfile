ARG BASE_IMAGE_DEV=node:24.22.1-alpine3.23@sha256:0468540aa58203ff9e40c2aab3907c52644ab818af6176b1c70a026137dc92a2
ARG BASE_IMAGE=nginx:1.30.6-alpine3.24-slim

FROM alpine/git AS src
ARG UPSTREAM_REPO
ARG UPSTREAM_TAG
ARG UPSTREAM_COMMIT
RUN git clone --depth 1 --branch "${UPSTREAM_TAG}" "${UPSTREAM_REPO}" /src \
 && test "$(git -C /src rev-parse HEAD)" = "${UPSTREAM_COMMIT}"

# Stage 1: Build the application
FROM ${BASE_IMAGE_DEV} AS builder

WORKDIR /app

# Copy package.json and pnpm-lock.yaml
COPY --from=src /src/package.json /src/pnpm-lock.yaml /src/pnpm-workspace.yaml /src/.npmrc ./

# Install dependencies (including devDependencies) for build-time tooling
RUN corepack enable pnpm && pnpm install --frozen-lockfile

# Copy the rest of the application code
COPY --from=src /src/ /app/

# Build the application bundle
RUN pnpm run build

# Stage 2: Serve with Nginx
FROM ${BASE_IMAGE}

# Temporary guard until upstream nginx alpine image refreshes vulnerable Alpine packages
RUN apk add --no-cache --upgrade \
    'libexpat>=2.8.2-r0' \
    'libpng>=1.6.56-r0' \
    'musl>=1.2.5-r23' \
    'musl-utils>=1.2.5-r23' \
    'libcrypto3>=3.5.8-r0' \
    'libssl3>=3.5.8-r0'

# Copy the build output from the builder stage
COPY --from=builder /app/dist /usr/share/nginx/html

# Copy custom nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Inject runtime config before starting nginx
COPY --from=src /src/docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

# Expose port 80
EXPOSE 80

# Start Nginx
CMD ["/docker-entrypoint.sh"]
