FROM debian:trixie-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    jq procps nano curl ca-certificates git \
    && GH="https://github.com" \
    && ARCH=$(uname -m) \
    && curl -fsSL "${GH}/tsl0922/ttyd/releases/download/1.7.7/ttyd.${ARCH}" -o /usr/local/bin/ttyd \
    && chmod +x /usr/local/bin/ttyd \
    && git clone --depth 1 "${GH}/papergion/raspy_scsgate_exe.git" /tmp/repo \
    && if [ "$ARCH" = "aarch64" ]; then \
         mv /tmp/repo/bin64 /app; \
       else \
         mv /tmp/repo/x86_64 /app; \
       fi \
    && rm -rf /tmp/repo \
    && apt-get purge -y curl git && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

COPY run.sh /run.sh

RUN echo "/app" > /etc/ld.so.conf.d/scsgate.conf && ldconfig \
    && chmod +x /app/* /run.sh

WORKDIR /config
CMD [ "/run.sh" ]
