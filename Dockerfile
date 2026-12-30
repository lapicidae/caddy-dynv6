# Define Caddy version as an argument with a default value.
# This allows overriding the version via CI/CD build arguments while providing a baseline for Dependabot.
ARG CADDY_VERSION=2.11.4

FROM --platform=$BUILDPLATFORM caddy:${CADDY_VERSION}-builder-alpine AS builder
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT

ENV CGO_ENABLED=0 \
    XCADDY_GO_BUILD_FLAGS="-trimpath -ldflags '-s -w'"

RUN case "${TARGETARCH}" in \
      arm) export GOARM="${TARGETVARIANT#v}" ;; \
    esac; \
    GOOS="${TARGETOS}" \
    GOARCH="${TARGETARCH}" \
    xcaddy build \
    --with github.com/KuyomieKurama/dynv6

FROM caddy:${CADDY_VERSION}-alpine

COPY --from=builder /usr/bin/caddy /usr/bin/caddy

ARG authors="A. Hemmerle <github.com/lapicidae>" \
    baseDigest \
    dateTime \
    dynv6Revision \
    caddyVersion

LABEL org.opencontainers.image.authors="${authors}" \
      org.opencontainers.image.base.digest="${baseDigest}" \
      org.opencontainers.image.base.name="docker.io/library/caddy:alpine" \
      org.opencontainers.image.created="${dateTime}" \
      org.opencontainers.image.description="Caddy web server with the dynv6 DNS provider plugin" \
      org.opencontainers.image.documentation="https://github.com/lapicidae/caddy-dynv6/blob/main/README.md" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.revision="${dynv6Revision}" \
      org.opencontainers.image.source="https://github.com/lapicidae/caddy-dynv6" \
      org.opencontainers.image.title="caddy-dynv6" \
      org.opencontainers.image.url="https://github.com/lapicidae/caddy-dynv6/blob/main/README.md" \
      org.opencontainers.image.version="${caddyVersion}" \
      io.github.lapicidae.plugin.dynv6.revision="${dynv6Revision}"
