FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Ho_Chi_Minh \
    PORT=8080 \
    PYTHONUNBUFFERED=1

RUN apt update && apt install -y curl ca-certificates tzdata python3 \
    && ln -snf /usr/share/zoneinfo/$TZ /etc/localtime \
    && dpkg-reconfigure -f noninteractive tzdata \
    && apt clean && rm -rf /var/lib/apt/lists/*

RUN curl -sSf https://sshx.io/get | sh \
    && mv /root/.local/bin/sshx /usr/local/bin/sshx

RUN printf '#!/bin/bash\nset -e\necho "{\"status\":\"ok\",\"port\":\"8080\"}" > /health.json\npython3 -m http.server 8080 --directory / &>/dev/null &\nsleep 2\ncurl -sf http://localhost:8080/health.json || echo "Health check pending"\necho "SSHX Terminal Ready"\nexec sshx\n' > /start.sh \
    && chmod +x /start.sh

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
    CMD curl -fs http://localhost:8080/health.json || exit 1

CMD ["/start.sh"]
