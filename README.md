# Taste Realm（味界探索）

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](./LICENSE)

**简体中文** | [English](./doc/README.en.md) | [日本語](./doc/README.ja.md) | [繁體中文](./doc/README.zh-TW.md)

**味界探索**全栈菜谱平台 Monorepo，整合后端服务、Web 管理后台、uni-app 跨平台客户端以及 Docker Compose 一键容器编排，保留各子模块完整 Git 提交历史。

---

## 项目架构与模块

| 模块 | 说明 | 技术栈 | 默认端口 |
|---|---|---|---|
| [`api/`](./api) | 后端接口与文件上传服务 | Spring Boot 2.4.4 / Java 1.8 / MyBatis-Plus 3.4.2 / Druid / MySQL | `8088` |
| [`web/`](./web) | Web 菜谱管理后台 | Vue 3.4 / TypeScript 5.2 / Vite 5.1 / Element Plus / Pinia | `8080` |
| [`uni/`](./uni) | 跨平台客户端（H5 / 小程序 / App） | Vue 3.2 / uni-app 3.0 / Vite 4.0 / vk-uview-ui / uni-ui | `8081`（H5 容器） |
| [`deployment/`](./deployment) | 容器镜像与编排配置 | Multi-stage Dockerfiles + Docker Compose (`mysql` / `api` / `web` / `uni`) | `8080` / `8081` / `8088` |

### 目录结构

```text
taste-realm/
├── api/                        # Spring Boot 多模块后端（含 usedshop.sql 与 .env.example）
│   ├── pom.xml
│   ├── usedshop.sql
│   ├── .env.example
│   ├── shop-base-common/
│   └── shop-base-web/
├── web/                        # Vue 3 + TypeScript 管理后台（含 .env.example）
├── uni/                        # uni-app 跨端应用（含 .env.example）
├── deployment/                 # Docker 容器编排
│   ├── docker-compose.yml
│   ├── .env.example
│   ├── README.md
│   ├── docker/                 # api / web / uni 多阶段 Dockerfile
│   ├── nginx/                  # web / uni 反向代理配置
│   └── mysql/                  # MySQL 字符集与时区配置
├── doc/                        # 多语言 README 翻译（EN / JA / ZH-TW）
│   ├── README.en.md
│   ├── README.ja.md
│   └── README.zh-TW.md
├── .dockerignore
├── .gitignore
├── LICENSE
└── README.md                   # 简体中文文档
```

---

## 方式一：Docker Compose 一键部署（推荐）

需要 Docker 与 Docker Compose v2。

1. 复制并编辑部署环境变量（**请务必修改默认数据库密码**）：
   ```bash
   cd deployment
   cp .env.example .env
   ```
2. 构建并启动全部容器（`mysql` → `api` → `web` / `uni` 按健康检查依次就绪）：
   ```bash
   docker compose up -d --build
   ```
3. 默认访问地址：
   - **管理后台 (`web`)**：`http://localhost:8080`
   - **移动端 H5 (`uni`)**：`http://localhost:8081`
   - **后端 API (`api`)**：`http://localhost:8088`
   - **MySQL (`mysql`)**：`127.0.0.1:3306`（首次启动自动导入 `api/usedshop.sql`）

更多构建参数、备份与运维说明见 [`deployment/README.md`](./deployment/README.md)。

---

## 方式二：本地开发环境启动

各模块均通过 `.env` 管理环境变量（所有 `.env` 文件已被 `.gitignore` 忽略，切勿提交真实密钥）。

### 1. 后端 (`api/`)
- **环境要求**：JDK 1.8+、Maven 3.6+、MySQL 5.7 / 8.0+
- **初始化数据库**：创建数据库并导入 [`api/usedshop.sql`](./api/usedshop.sql)（仅含表结构）
- **配置环境变量**：复制 `api/.env.example` 为 `api/.env` 并填写真实数据库连接与密码（Spring Boot 2.4 原生按 `.properties` 格式加载 `.env`，**值请勿加引号**，路径使用 `/`）：
  ```env
  SERVER_PORT=8088
  DB_URL=jdbc:mysql://localhost:3306/usedShop?useUnicode=true&characterEncoding=utf8&serverTimezone=GMT%2B8&zeroDateTimeBehavior=convertToNull&useSSL=false
  DB_USERNAME=root
  DB_PASSWORD=your_password
  UPLOAD_PATH=D:/images/
  UPLOAD_LOAD_PATH=file:D://images/
  ```
- **编译与启动**：
  ```bash
  cd api
  mvn clean package
  java -jar shop-base-web/shop-base-web/target/shop-base-web-1.0-SNAPSHOT.jar
  ```

### 2. Web 管理后台 (`web/`)
- **环境要求**：Node.js >= 16、npm >= 8
- **配置环境变量**：复制 `web/.env.example` 为 `web/.env`：
  ```env
  VITE_DEV_PORT=8080
  VITE_API_TARGET=http://localhost:8088
  VITE_API_BASE_URL=/api
  VITE_FILE_BASE_URL=http://localhost:8088
  ```
- **启动开发服务**：
  ```bash
  cd web
  npm install
  npm run dev
  ```

### 3. 跨端移动端 (`uni/`)
- **环境要求**：Node.js >= 14（或使用 HBuilderX）
- **配置环境变量**：复制 `uni/.env.example` 为 `uni/.env`：
  ```env
  VITE_API_BASE_URL=http://localhost:8088
  VITE_FILE_BASE_URL=http://localhost:8088
  ```
- **启动开发服务**：
  ```bash
  cd uni
  npm install
  npm run dev:h5         # H5
  npm run dev:mp-weixin  # 微信小程序
  npm run dev:app        # App
  ```

---

## 核心业务模块

- **菜谱与分类**：菜谱发布/审核/上下架（`/api/goods`）、菜系分类（`/api/category`）、食材分类（`/api/ingredients`）、首页轮播（`/api/swiper`）
- **用户与权限**：后台管理员与 RBAC 菜单权限（`/api/sysUser`、`/api/menu`）、移动端用户与收藏（`/api/wxUser`、`/api/userCollection`）
- **媒体上传**：图片与视频上传接口（`/api/upload/uploadImage`），静态资源映射至 `/images/**`

---

## 开发注意事项

- **`api/` 模块目录**：Maven 根 `pom.xml` 实际构建内层 `shop-base-common/shop-base-common` 与 `shop-base-web/shop-base-web`。
- **数据库名大小写**：`api/usedshop.sql` 使用小写库名 `usedshop`，在区分表名/库名大小写的 Linux MySQL 环境下请确保 `DB_URL` 中的库名与实际一致。
- **跨端图片访问**：容器部署模式下 `web` 和 `uni`（H5）默认通过 Nginx 同源代理访问 `/images/**`；若微信小程序或 App 端需要读取后台写入数据库的图片地址，请将 `deployment/.env` 中的 `WEB_FILE_BASE_URL` 配置为公网可访问的后端域名。

---

## 开源许可（License）

Copyright © 2026 [yufengOvO](https://github.com/yufengOvO)

本项目采用 **[GNU General Public License v3.0 (GPL-3.0)](./LICENSE)** 开源许可协议：
- 使用、修改或再分发本项目时，**必须保留原作者版权与署名声明**，并清晰标明所作修改；
- 基于本项目进行修改或二次开发并向外分发时，**衍生作品必须同样以 GPL-3.0 协议开源**；
- 详见根目录 [`LICENSE`](./LICENSE) 文件。
