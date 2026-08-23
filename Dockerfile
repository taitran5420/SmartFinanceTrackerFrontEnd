# ---- Build stage ----
FROM node:22-alpine AS build
WORKDIR /app

# Copy only package manifests first, so this layer (dependency install) is
# cached and skipped on rebuilds where only src/ changed.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

# ---- Runtime stage ----
# Caddy instead of Nginx: it serves static files, reverse-proxies /api/, AND
# auto-manages Let's Encrypt HTTPS certs itself — one process doing what
# previously needed Nginx + a separate certbot setup. Base image's default
# CMD already runs `caddy run --config /etc/caddy/Caddyfile`.
FROM caddy:2-alpine

COPY Caddyfile /etc/caddy/Caddyfile
COPY --from=build /app/dist/smart-finance-tracker/browser /srv

EXPOSE 80 443
