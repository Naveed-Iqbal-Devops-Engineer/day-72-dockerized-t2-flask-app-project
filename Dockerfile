# --- Stage 1: Build ---
FROM python:3.9-slim AS builder
WORKDIR /build

# Build dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    default-libmysqlclient-dev \
    pkg-config \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip wheel --no-cache-dir --no-deps --wheel-dir /build/wheels -r requirements.txt


# --- Stage 2: Final (Is mein humne gcc aur dev libraries add ki hain) ---
FROM python:3.9-slim
WORKDIR /app

# MySQL ke liye zaroori libraries aur compiler
RUN apt-get update && apt-get install -y \
    gcc \
    default-libmysqlclient-dev \
    pkg-config \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

# Wheels copy aur install karein
COPY --from=builder /build/wheels /wheels
RUN pip install --no-cache-dir /wheels/*

# Security: Non-root user setup
RUN addgroup --system flaskgroup && adduser --system --group flaskuser
COPY --chown=flaskuser:flaskgroup . .
USER flaskuser

EXPOSE 3000

CMD ["python", "app.py"]
