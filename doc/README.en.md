# Taste Realm

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](../LICENSE)

[简体中文](../README.md) | **English** | [日本語](./README.ja.md) | [繁體中文](./README.zh-TW.md)

**Taste Realm** is a full-stack recipe platform monorepo combining a Spring Boot backend, a Vue 3 admin dashboard, a cross-platform uni-app client, and one-command Docker Compose orchestration, while preserving the complete Git commit history of all three modules.

---

## Architecture & Modules

| Module | Description | Tech Stack | Default Port |
|---|---|---|---|
| [`api/`](../api) | Backend REST API & media upload service | Spring Boot 2.4.4 / Java 1.8 / MyBatis-Plus 3.4.2 / Druid / MySQL | `8088` |
| [`web/`](../web) | Web admin dashboard | Vue 3.4 / TypeScript 5.2 / Vite 5.1 / Element Plus / Pinia | `8080` |
| [`uni/`](../uni) | Cross-platform client (H5 / Mini Program / App) | Vue 3.2 / uni-app 3.0 / Vite 4.0 / vk-uview-ui / uni-ui | `8081` (H5 container) |
| [`deployment/`](../deployment) | Container images & orchestration | Multi-stage Dockerfiles + Docker Compose (`mysql` / `api` / `web` / `uni`) | `8080` / `8081` / `8088` |

### Directory Structure

```text
taste-realm/
├── api/                        # Spring Boot multi-module backend (with usedshop.sql & .env.example)
│   ├── pom.xml
│   ├── usedshop.sql
│   ├── .env.example
│   ├── shop-base-common/
│   └── shop-base-web/
├── web/                        # Vue 3 + TypeScript admin dashboard (with .env.example)
├── uni/                        # uni-app cross-platform client (with .env.example)
├── deployment/                 # Docker container orchestration
│   ├── docker-compose.yml
│   ├── .env.example
│   ├── README.md
│   ├── docker/                 # Multi-stage Dockerfiles for api / web / uni
│   ├── nginx/                  # Nginx reverse proxy configs for web / uni
│   └── mysql/                  # MySQL charset & timezone config
├── doc/                        # Translated READMEs (EN / JA / ZH-TW)
│   ├── README.en.md
│   ├── README.ja.md
│   └── README.zh-TW.md
├── .dockerignore
├── .gitignore
├── LICENSE
└── README.md                   # Simplified Chinese
```

---

## Option 1: Docker Compose Deployment (Recommended)

Requires Docker and Docker Compose v2.

1. Copy and edit the deployment environment file (**make sure to change the default database passwords**):
   ```bash
   cd deployment
   cp .env.example .env
   ```
2. Build and start all containers (`mysql` → `api` → `web` / `uni` start in order via health checks):
   ```bash
   docker compose up -d --build
   ```
3. Default endpoints:
   - **Admin Dashboard (`web`)**: `http://localhost:8080`
   - **Mobile H5 (`uni`)**: `http://localhost:8081`
   - **Backend API (`api`)**: `http://localhost:8088`
   - **MySQL (`mysql`)**: `127.0.0.1:3306` (automatically imports `api/usedshop.sql` on first startup)

See [`deployment/README.md`](../deployment/README.md) for build args, backups, and operations.

---

## Option 2: Local Development

Every module reads configuration from `.env` (all `.env` files are ignored by `.gitignore`; never commit real credentials).

### 1. Backend (`api/`)
- **Prerequisites**: JDK 1.8+, Maven 3.6+, MySQL 5.7 / 8.0+
- **Initialize Database**: Create the database and import [`api/usedshop.sql`](../api/usedshop.sql) (schema only)
- **Configure `.env`**: Copy `api/.env.example` to `api/.env` and fill in your database connection and password (Spring Boot 2.4 loads `.env` using Java `.properties` format — **do not wrap values in quotes**, and use `/` for paths):
  ```env
  SERVER_PORT=8088
  DB_URL=jdbc:mysql://localhost:3306/usedShop?useUnicode=true&characterEncoding=utf8&serverTimezone=GMT%2B8&zeroDateTimeBehavior=convertToNull&useSSL=false
  DB_USERNAME=root
  DB_PASSWORD=your_password
  UPLOAD_PATH=D:/images/
  UPLOAD_LOAD_PATH=file:D://images/
  ```
- **Build & Run**:
  ```bash
  cd api
  mvn clean package
  java -jar shop-base-web/shop-base-web/target/shop-base-web-1.0-SNAPSHOT.jar
  ```

### 2. Web Admin Dashboard (`web/`)
- **Prerequisites**: Node.js >= 16, npm >= 8
- **Configure `.env`**: Copy `web/.env.example` to `web/.env`:
  ```env
  VITE_DEV_PORT=8080
  VITE_API_TARGET=http://localhost:8088
  VITE_API_BASE_URL=/api
  VITE_FILE_BASE_URL=http://localhost:8088
  ```
- **Start Dev Server**:
  ```bash
  cd web
  npm install
  npm run dev
  ```

### 3. Cross-Platform Client (`uni/`)
- **Prerequisites**: Node.js >= 14 (or HBuilderX)
- **Configure `.env`**: Copy `uni/.env.example` to `uni/.env`:
  ```env
  VITE_API_BASE_URL=http://localhost:8088
  VITE_FILE_BASE_URL=http://localhost:8088
  ```
- **Start Dev Server**:
  ```bash
  cd uni
  npm install
  npm run dev:h5         # H5
  npm run dev:mp-weixin  # WeChat Mini Program
  npm run dev:app        # App
  ```

---

## Core Features

- **Recipes & Taxonomy**: Recipe publishing, review, and status control (`/api/goods`), cuisine categories (`/api/category`), ingredient categories (`/api/ingredients`), and home banners (`/api/swiper`)
- **Users & RBAC**: Admin users and menu permissions (`/api/sysUser`, `/api/menu`), mobile users and favorites (`/api/wxUser`, `/api/userCollection`)
- **Media Upload**: Image and video uploads (`/api/upload/uploadImage`), statically served under `/images/**`

---

## Development Notes

- **`api/` Module Layout**: Root `api/pom.xml` builds the inner `shop-base-common/shop-base-common` and `shop-base-web/shop-base-web` modules.
- **Database Name Case Sensitivity**: `api/usedshop.sql` uses lowercase `usedshop`. On case-sensitive Linux MySQL instances, make sure the database name in `DB_URL` matches your actual schema name.
- **Cross-Client Media URLs**: Under Docker Compose, `web` and `uni` (H5) serve `/images/**` through same-origin Nginx reverse proxies by default. If a WeChat Mini Program or native App reads image URLs stored by `web`, set `WEB_FILE_BASE_URL` in `deployment/.env` to your public backend origin before rebuilding `web`.

---

## License

Copyright © 2026 [yufengOvO](https://github.com/yufengOvO)

This project is licensed under the **[GNU General Public License v3.0 (GPL-3.0)](../LICENSE)**:
- Any use, modification, or redistribution **must preserve the original copyright and author attribution notices** and clearly state any changes made;
- Any modified or derivative works distributed publicly **must also be open-sourced under GPL-3.0**;
- See the root [`LICENSE`](../LICENSE) file for full details.
