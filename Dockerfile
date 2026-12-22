FROM node:24-slim

# Install ffmpeg for media/sticker processing and git/ca-certificates for package installs
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    git \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV NODE_ENV=production

# Copy dependency manifests first for better Docker layer caching
COPY package*.json ./

# Install production dependencies only (works with or without package-lock.json)
RUN if [ -f package-lock.json ]; then \
      npm ci --omit=dev; \
    else \
      npm install --omit=dev; \
    fi

# Copy pre-built application files from your CI workflow
COPY . .

# Ensure the Baileys session folder exists and is writable by the non-root node user
RUN mkdir -p /app/auth && chown -R node:node /app

USER node

# Expose default Express port if used for QR pairing, webhooks, or health checks
EXPOSE 3000

# Run node directly instead of "npm start" so dependencies aren't reinstalled on every boot
CMD ["node", "index.js"]
