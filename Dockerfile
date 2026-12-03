FROM amazoncorretto:25-alpine-jdk
LABEL org.opencontainers.image.authors="Haiyo.Lunarstar!"

RUN apk upgrade --no-cache \
    && apk --no-cache add \
        bash \
        bash-completion \
        bash-doc \
        ca-certificates \
        curl \
        graphicsmagick \
        ghostscript \
        ffmpeg \
        exiftool \
        ttf-dejavu \
        fontconfig \
        unzip \
        su-exec \
        shadow \
    && update-ca-certificates

ENV PUID=0
ENV PGID=0

RUN curl -fsSL -o /tmp/CrushMFT27.zip https://crushftp.com/early27/CrushMFT27.zip
COPY ./setup.sh /var/opt/setup.sh

RUN sed -i 's/\r$//' /var/opt/setup.sh && chmod +x /var/opt/setup.sh

VOLUME [ "/var/opt/CrushMFT27" ]

ENTRYPOINT [ "/bin/bash", "/var/opt/setup.sh" ]

HEALTHCHECK --interval=1m --timeout=5s --start-period=30s \
  CMD curl -fsS "${CRUSH_ADMIN_PROTOCOL}://127.0.0.1:${CRUSH_ADMIN_PORT}/WebInterface/api/readyz" | grep -q '"ready"' || ps aux | grep -v grep | grep -qE "CrushLauncher\.jar|CrushFTP\.jar|CrushFTPJarProxy\.jar" || exit 1

ENV CRUSH_ADMIN_PROTOCOL=http
ENV CRUSH_ADMIN_PORT=8080

EXPOSE 21 443 2000-2100 2222 8080 9090
