# ── base image ────────────────────────────────────────────────────────────────
# Alpine is ~7MB vs Debian's ~80MB — much lighter for a proxy-only workload.
FROM alpine:3.19

# ── system dependencies ────────────────────────────────────────────────────────
RUN echo "📦 Installing system dependencies..." && \
    apk add --no-cache \
      bash \
      curl \
      wget \
      unzip \
      ca-certificates \
      python3 \
    && echo "✅ Dependencies installed"

# ── install xray ───────────────────────────────────────────────────────────────
COPY install.sh /app/install.sh
RUN chmod +x /app/install.sh && /app/install.sh

# ── copy config & startup ──────────────────────────────────────────────────────
COPY config.template.json /etc/config.template.json
COPY startup.sh /app/startup.sh
RUN chmod +x /app/startup.sh

WORKDIR /app

# ── expose proxy port ──────────────────────────────────────────────────────────
EXPOSE 443

CMD ["/app/startup.sh"]
