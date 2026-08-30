FROM ubuntu:24.04

# Install minimal runtime dependencies
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        tar \
    && rm -rf /var/lib/apt/lists/*

# Download the prebuilt Proton Drive CLI (linux/x64-baseline build).
# The baseline build avoids AVX2 instructions, which is required on many
# NAS and embedded CPUs that otherwise crash with 'Illegal instruction'.
RUN curl -fsSL -o /tmp/proton-drive.tar.gz \
        "https://proton.me/download/drive/cli/linux/x64-baseline/proton-drive.tar.gz" \
    && mkdir -p /opt/proton-drive \
    && tar -xzf /tmp/proton-drive.tar.gz -C /opt/proton-drive \
    && rm /tmp/proton-drive.tar.gz \
    && PDCLI="$(find /opt/proton-drive -type f -name proton-drive | head -n1)" \
    && test -n "$PDCLI" \
    && chmod +x "$PDCLI" \
    && ln -s "$PDCLI" /usr/local/bin/proton-drive

# Store all cache, app data, logs (and the unsafe_file credentials) in a
# single mountable volume so state survives container restarts.
ENV PROTON_DRIVE_CACHE_DIR=/data
# OS keychains aren't available in containers; persist the session to a
# plaintext file inside /data instead. Protect the volume accordingly.
ENV PROTON_DRIVE_CREDENTIALS_STORE=unsafe_file
ENV PROTON_DRIVE_LOG_LEVEL=INFO

RUN mkdir -p /data
VOLUME ["/data"]

WORKDIR /data

ENTRYPOINT ["proton-drive"]
