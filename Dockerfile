FROM --platform=$BUILDPLATFORM golang:1.24-alpine AS builder

ARG TARGETOS
ARG TARGETARCH
ARG TARGETVARIANT

# Install dependencies
RUN apk add --no-cache git make

# Set working directory
WORKDIR /build

# Clone the cs-firewall-bouncer repository
ARG VERSION=v0.0.34
RUN git clone --depth 1 --branch ${VERSION} https://github.com/crowdsecurity/cs-firewall-bouncer.git .

# Build for target architecture
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} GOARM=7 \
    go build -ldflags "-s -w" -o crowdsec-firewall-bouncer

# Final stage - minimal runtime image
FROM alpine:latest

# Build arguments for OCI labels
ARG BUILD_DATE
ARG VCS_REF
ARG VERSION=v0.0.34

# OCI Standard Labels
LABEL org.opencontainers.image.title="cs-firewall-bouncer-armv7"
LABEL org.opencontainers.image.description="CrowdSec Firewall Bouncer for ARM devices (ARMv7/ARM64/AMD64)"
LABEL org.opencontainers.image.authors="Mattia Giovannini"
LABEL org.opencontainers.image.source="https://github.com/YOURUSERNAME/cs-firewall-bouncer-armv7"
LABEL org.opencontainers.image.url="https://github.com/YOURUSERNAME/cs-firewall-bouncer-armv7"
LABEL org.opencontainers.image.documentation="https://github.com/YOURUSERNAME/cs-firewall-bouncer-armv7#readme"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.vendor="Mattia Giovannini"
LABEL org.opencontainers.image.version="${VERSION}"
LABEL org.opencontainers.image.created="${BUILD_DATE}"
LABEL org.opencontainers.image.revision="${VCS_REF}"
LABEL org.opencontainers.image.base.name="docker.io/library/alpine:latest"

# Install required packages for iptables
RUN apk add --no-cache iptables ip6tables ipset

# Copy binary from builder
COPY --from=builder /build/crowdsec-firewall-bouncer /usr/local/bin/

# Create config directory
RUN mkdir -p /etc/crowdsec/bouncers

# Set entrypoint
ENTRYPOINT ["/usr/local/bin/crowdsec-firewall-bouncer"]
CMD ["-c", "/etc/crowdsec/bouncers/crowdsec-firewall-bouncer.yaml"]
