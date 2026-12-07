# Base: slim Debian to keep image small
FROM debian:bullseye-slim

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Install base system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    wget \
    git \
    gnupg \
    build-essential \
    libssl-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    libffi-dev \
    liblzma-dev \
    zlib1g-dev \
    libncursesw5-dev \
    xz-utils \
    tk-dev \
    uuid-dev \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------
# Install uv (manages its own Python)
# ---------------------------
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

# ---------------------------
# Install Node.js 22.16.0
# ---------------------------
# RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
#     apt-get install -y nodejs && \
#     node -v && npm -v
RUN curl -fsSL https://nodejs.org/dist/v22.16.0/node-v22.16.0-linux-x64.tar.xz -o node.tar.xz && \
    tar -xf node.tar.xz && \
    mv node-v22.16.0-linux-x64 /usr/local/node && \
    ln -s /usr/local/node/bin/node /usr/local/bin/node && \
    ln -s /usr/local/node/bin/npm /usr/local/bin/npm && \
    ln -s /usr/local/node/bin/npx /usr/local/bin/npx && \
    rm node.tar.xz

# ---------------------------
# Set up project
# ---------------------------
# Set work directory
WORKDIR /app

# Copy Django dependencies and lockfile
COPY pyproject.toml uv.lock .python-version ./

# Sync dependencies from the lockfile (uv installs its own Python 3.9)
RUN uv sync --frozen --no-dev --compile-bytecode

# Copy full project
COPY . .

# Install frontend dependencies
WORKDIR /app/UI
RUN npm install

# # Global tool for concurrent processes (optional)
# RUN npm install -g npm-run-all

# Return to root app directory
WORKDIR /app

# Copy and configure start script
COPY start.sh /start.sh
RUN chmod +x /start.sh

# Expose ports
EXPOSE 8000 5173 3000

CMD ["/start.sh"]
