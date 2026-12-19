# syntax=docker/dockerfile:1.7

FROM node:20.19-alpine AS builder
WORKDIR /app

ARG NPM_REGISTRY=https://registry.npmmirror.com
ARG VITE_API_BASE_URL=/api
ARG VITE_FILE_BASE_URL=

ENV VITE_API_BASE_URL=${VITE_API_BASE_URL} \
    VITE_FILE_BASE_URL=${VITE_FILE_BASE_URL}

COPY web/package.json web/package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm config set registry "${NPM_REGISTRY}" \
    && npm ci

COPY web/ ./
RUN npm run build

FROM nginxinc/nginx-unprivileged:1.27-alpine AS runtime

COPY deployment/nginx/web.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD wget -q --spider http://127.0.0.1:8080/healthz || exit 1
