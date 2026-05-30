# ── Stage 1: Install dependencies ───────────────────────────
FROM node:20-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci --omit=dev

# ── Stage 2: Runtime image ───────────────────────────────────
FROM node:20-alpine

WORKDIR /app

# Copy deps from builder
COPY --from=builder /app/node_modules ./node_modules

# Copy app source + static files (from current build context)
COPY server.js ./
COPY public/ ./public/

# Non-root user for security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

EXPOSE 3000

CMD ["node", "server.js"]

# ────────────────────────────────────────────────────────────
# Build from INSIDE this folder:
#   docker build -t learn-app:1.0.0 .
#   docker run -p 3000:3000 learn-app:1.0.0
#   → open http://localhost:3000
