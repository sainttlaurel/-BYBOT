# ── BY BOTS — Railway-ready Dockerfile ───────────────────────────────────────
# Python 3.11-slim keeps the image lean while staying compatible with all deps.
FROM python:3.11-slim

# ── Environment ───────────────────────────────────────────────────────────────
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    # Tell Playwright where to store browser binaries inside the image
    PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
    # Prevent pip from prompting
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

WORKDIR /app

# ── System dependencies for Playwright / Chromium ────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    wget \
    gnupg \
    && rm -rf /var/lib/apt/lists/*

# ── Python dependencies ───────────────────────────────────────────────────────
COPY config/requirements.txt ./requirements.txt
RUN pip install -r requirements.txt \
    # Install Chromium and all its OS-level deps in one step
    && playwright install --with-deps chromium

# ── Application source ────────────────────────────────────────────────────────
COPY . .

# ── Runtime directories ───────────────────────────────────────────────────────
# /app/logs and /app/data will be populated at runtime.
# On Railway these are ephemeral; on Docker Compose they can be mounted.
RUN mkdir -p logs data cookies

# ── Health check ─────────────────────────────────────────────────────────────
# Railway uses the lock file the bot writes to confirm it is running.
HEALTHCHECK --interval=60s --timeout=10s --start-period=30s --retries=3 \
    CMD python -c "import os, sys; sys.exit(0 if os.path.exists('/app/.bybots.lock') else 1)"

# ── Start ─────────────────────────────────────────────────────────────────────
# Run bot.py directly — Railway restarts the container automatically on crash,
# so a separate watchdog process is not needed.
CMD ["python", "src/bot.py"]
