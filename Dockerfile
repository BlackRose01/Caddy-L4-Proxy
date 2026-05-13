# Caddy Builder
FROM golang:alpine AS builder

ARG ARG_CADDY_L4_MODULE=github.com/mholt/caddy-l4
ARG ARG_CADDY_VERSION=latest
ARG ARG_L4_VERSION=latest

ENV CADDY_L4_MODULE=$ARG_CADDY_L4_MODULE
ENV CADDY_VERSION=$ARG_CADDY_VERSION
ENV L4_VERSION=$ARG_L4_VERSION

RUN apk add --no-cache git && \
    go install github.com/caddyserver/xcaddy/cmd/xcaddy@latest && \
    BUILD_VER=$([ "$CADDY_VERSION" != "latest" ] && echo "$CADDY_VERSION" || echo "") && \
    L4_REF=$([ "$L4_VERSION" != "latest" ] && echo "${CADDY_L4_MODULE}@${L4_VERSION}" || echo "${CADDY_L4_MODULE}") && \
    xcaddy build ${BUILD_VER} --with "${L4_REF}" --output /usr/local/bin/caddy

# Caddy Image
FROM alpine:latest

RUN apk add --no-cache openssh-client ca-certificates tzdata && \
    rm -rf /var/cache/apk/*

COPY --from=builder /usr/local/bin/caddy /usr/local/bin/caddy

EXPOSE 80 443 2019

ENTRYPOINT ["caddy"]

CMD ["run"]
