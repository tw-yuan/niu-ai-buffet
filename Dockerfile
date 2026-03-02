FROM node:20-slim

# sharp needs these for native bindings on Debian slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 make g++ \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Install dependencies first (layer cache)
COPY package*.json ./
RUN npm ci --omit=dev

# Copy application files
COPY server.js ./
COPY public/ ./public/

# Copy pre-downloaded Tesseract language data (avoids downloading at runtime)
COPY eng.traineddata ./

# Data directory for SQLite (will be mounted as a volume)
RUN mkdir -p /app/data

EXPOSE 3000

CMD ["node", "server.js"]
