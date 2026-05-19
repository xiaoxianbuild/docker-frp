# Stage 1: Download and Extract
FROM --platform=$BUILDPLATFORM alpine:3.22 AS downloader

ARG FRP_VERSION=0.68.1
ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT

RUN apk add --no-cache curl tar

RUN set -xe && \
    case "${TARGETARCH}" in \
        amd64) FRP_ARCH="amd64" ;; \
        arm64) FRP_ARCH="arm64" ;; \
        *) echo "Unsupported architecture: ${TARGETARCH}"; exit 1 ;; \
    esac && \
    FRP_DIR="frp_${FRP_VERSION}_${TARGETOS}_${FRP_ARCH}" && \
    FRP_TAR="frp_${FRP_VERSION}_${TARGETOS}_${FRP_ARCH}.tar.gz" && \
    DOWNLOAD_URL="https://github.com/fatedier/frp/releases/download/v${FRP_VERSION}/${FRP_TAR}" && \
    echo "Downloading ${DOWNLOAD_URL}..." && \
    curl -sSL -O "${DOWNLOAD_URL}" && \
    tar -xzf "${FRP_TAR}" && \
    mv "${FRP_DIR}" /tmp/frp

# Stage 2: Final Runtime Image
FROM alpine:3.22

RUN apk add --no-cache tzdata ca-certificates

# Create config directory
RUN mkdir -p /etc/frp

# Copy binaries and default config files from downloader stage
COPY --from=downloader /tmp/frp/frps /usr/local/bin/frps
COPY --from=downloader /tmp/frp/frpc /usr/local/bin/frpc
COPY --from=downloader /tmp/frp/frps.toml /etc/frp/frps.toml
COPY --from=downloader /tmp/frp/frpc.toml /etc/frp/frpc.toml

# Expose common frp ports (7000 for frp server, 7500 for admin dashboard)
EXPOSE 7000 7500 80 443

# By default, run the frpc server.
# This can easily be overridden to run frpc by specifying CMD: ["frps", "-c", "/etc/frp/frps.toml"]
CMD ["frpc", "-c", "/etc/frp/frpc.toml"]
