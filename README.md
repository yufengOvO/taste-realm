# Taste Realm（味界探索）Monorepo

由 3 个原独立仓库合并而来，均保留完整 Git 提交历史：

| 目录 | 原仓库 | 技术栈 | 默认端口 | 保留提交数 |
|---|---|---|---|---|
| `api/` | `yufengOvO/taste-realm-api` | Spring Boot 2.4.4 / Java 1.8 / MyBatis-Plus 3.4.2 / Druid / MySQL | `8088` | 8 |
| `web/` | `yufengOvO/taste-realm-web` | Vue 3.4 / TypeScript 5.2 / Vite 5.1 / Element Plus / Pinia | `8080` | 40 |
| `uni/` | `yufengOvO/taste-realm-mobile` | Vue 3.2 / uni-app 3.0 / Vite 4.0 / vk-uview-ui / uni-ui | H5 / 小程序 / App | 26 |
| `deployment/` | — | Docker 多阶段构建 + Docker Compose (`mysql` / `api` / `web` / `uni`) | `8080` / `8081` / `8088` | — |

---

## 安全与 `.env` 环境变量配置

3 个模块均已接入 `.env` 配置并移除源码中的硬编码连接/凭据（所有 `.env` 已被 `.gitignore` 忽略，仅提交 `.env.example` 模板）：

### 1. `api/.env`（模板：`api/.env.example`）
- Spring Boot 2.4 原生通过 `spring.config.import` 自动读取 `.env`（支持从项目根目录 `taste-realm/`、`taste-realm/api/` 或子模块目录启动）。
- **注意**：按 Java `.properties` 格式解析，**值不要加引号**，路径用正斜杠 `/`。
  ```env
  SERVER_PORT=8088
  DB_URL=jdbc:mysql://localhost:3306/usedShop?useUnicode=true&characterEncoding=utf8&serverTimezone=GMT%2B8&zeroDateTimeBehavior=convertToNull&useSSL=false
  DB_USERNAME=root
  DB_PASSWORD=your_password
  ```

### 2. `web/.env`（模板：`web/.env.example`）
- Vite 自动读取 `VITE_*` 变量，统一驱动开发代理、Axios `baseURL`、文件上传地址与静态文件前缀：
  ```env
  VITE_DEV_PORT=8080
  VITE_API_TARGET=http://localhost:8088
  VITE_API_BASE_URL=/api
  VITE_FILE_BASE_URL=http://localhost:8088
  ```

### 3. `uni/.env`（模板：`uni/.env.example`）
- uni-app（Vite 4）自动读取 `VITE_*` 变量，`src/common/http.js` 统一导出 `baseUrl`、`fileBaseUrl`、`uploadImageUrl` 供各页面复用：
  ```env
  VITE_API_BASE_URL=http://localhost:8088
  VITE_FILE_BASE_URL=http://localhost:8088
  ```

> **安全提醒**：原 `api/` 仓库历史上存在硬编码公网数据库 IP、数据库密码及微信 `appSecret`，已在本 Monorepo 的工作区与全部本地 Git 历史中清理；但 GitHub 公开原仓库 `yufengOvO/taste-realm-api` 历史中仍可见旧凭据，建议尽快**轮换数据库密码与微信 `appSecret`**。

---

## 各模块快速启动

### 1. `api/`（后端，默认 `8088`）
- 环境：JDK 1.8+、Maven 3.6+、MySQL 5.7/8.0+
- 导入 `api/usedshop.sql`（仅含表结构，无种子数据）
- 在 `api/.env` 填写数据库连接与密码
- 构建与运行：
  ```bash
  cd api
  mvn clean package
  java -jar shop-base-web/shop-base-web/target/shop-base-web.jar
  ```

### 2. `web/`（管理后台，默认 `8080`）
- 环境：Node.js >= 16、npm >= 8
- 确认 `web/.env` 配置正确后运行：
  ```bash
  cd web
  npm install
  npm run dev
  ```

### 3. `uni/`（跨平台移动端）
- 环境：Node.js >= 14（或使用 HBuilderX）
- 确认 `uni/.env` 配置正确后运行：
  ```bash
  cd uni
  npm install
  npm run dev:h5         # H5
  npm run dev:mp-weixin  # 微信小程序
  npm run dev:app        # App
  ```

### 4. 容器一键编排（`deployment/`）
- 编辑已忽略提交的 `deployment/.env`（模板见 `deployment/.env.example`，**请务必修改默认数据库密码**）：
  ```bash
  cd deployment
  docker compose up -d --build
  ```
- 详细说明见 `deployment/README.md`。

---

## 已知问题与检查备注

1. **`api/` 存在未被引用的旧版重复目录**：根目录 `api/pom.xml` 实际构建的是内层 `shop-base-common/shop-base-common` 与 `shop-base-web/shop-base-web`；外层 `shop-base-common/src` 与 `shop-base-web/src` 为遗留旧代码。
2. **库名大小写**：活跃 `application.yml` 默认库名为 `usedShop`，而 `usedshop.sql` 为小写 `usedshop`，在区分大小写的 Linux MySQL 上需统一。
3. **安全与鉴权现状**：`api/` 暂未配置 CORS、`@Auth` 注解尚未接拦截器/切面、用户密码使用无盐 MD5。
4. **大文件**：`uni/src/static/IMG_6088(20240215-184559).JPG` 体积约 7.40 MB。
