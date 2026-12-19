# syntax=docker/dockerfile:1.7

FROM node:18.20-alpine AS builder
WORKDIR /app

ARG NPM_REGISTRY=https://registry.npmmirror.com
ARG VITE_API_BASE_URL=
ARG VITE_FILE_BASE_URL=

ENV VITE_API_BASE_URL=${VITE_API_BASE_URL} \
    VITE_FILE_BASE_URL=${VITE_FILE_BASE_URL}

COPY uni/package.json uni/package-lock.json ./
RUN --mount=type=cache,target=/root/.npm \
    npm config set registry "${NPM_REGISTRY}" \
    && npm ci

COPY uni/ ./
RUN npm run build:h5

FROM nginxinc/nginx-unprivileged:1.27-alpine AS runtime

COPY deployment/nginx/uni.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist/build/h5 /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD wget -q --spider http://127.0.0.1:8080/healthz || exit 1
