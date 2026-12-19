# Taste Realm（味界探索）Monorepo

由 3 个原独立仓库合并而来，均保留完整 Git 提交历史：

| 目录 | 原仓库 | 技术栈 | 默认端口 | 保留提交数 |
|---|---|---|---|---|
| `api/` | `yufengOvO/taste-realm-api` | Spring Boot 2.4.4 / Java 1.8 / MyBatis-Plus 3.4.2 / Druid / MySQL | `8089` | 8 |
| `web/` | `yufengOvO/taste-realm-web` | Vue 3.4 / TypeScript 5.2 / Vite 5.1 / Element Plus / Pinia | `8080` | 40 |
| `uni/` | `yufengOvO/taste-realm-mobile` | Vue 3.2 / uni-app 3.0 / Vite 4.0 / vk-uview-ui / uni-ui | H5 / 小程序 / App | 26 |

---

## 安全与 `.env` 配置

- 原 `api/` 仓库历史上存在硬编码的公网数据库 IP、数据库密码及注释掉的微信 `appId`/`appSecret`，**已在本 Monorepo 的工作区与全部本地 Git 历史中清理并替换为本地默认连接与占位符**。
- `api/` 已通过 Spring Boot 原生 `spring.config.import` 接入 `.env` 读取（支持从项目根目录 `taste-realm/`、`taste-realm/api/` 或子模块目录启动）。
- 使用方式：
  1. 编辑已忽略提交的 `api/.env`（或从 `api/.env.example` 复制一份）；
  2. 填入真实的 `DB_URL`、`DB_USERNAME`、`DB_PASSWORD`（如需启用微信登录，再填入 `WX_APP_ID`、`WX_APP_SECRET`）；
  3. **注意**：Spring Boot 按 Java `.properties` 格式解析 `.env`，**值不要加引号**，路径请使用正斜杠 `/`。

> **安全提醒**：原 GitHub 公开仓库 `yufengOvO/taste-realm-api` 历史中可能仍保留旧凭据，建议尽快**轮换数据库密码与微信 `appSecret`**，并视情况清理原仓库历史或改为私有。

---

## 各模块快速启动

### 1. `api/`（后端）
- 环境：JDK 1.8+、Maven 3.6+、MySQL 5.7/8.0+
- 导入 `api/usedshop.sql`（仅含表结构，无种子数据）
- 在 `api/.env` 配置数据库连接
- 构建与运行：
  ```bash
  cd api
  mvn clean package
  java -jar shop-base-web/shop-base-web/target/shop-base-web.jar
  ```

### 2. `web/`（管理后台）
- 环境：Node.js >= 16、npm >= 8
- 运行：
  ```bash
  cd web
  npm install
  npm run dev   # http://localhost:8080，/api 代理到 http://localhost:8089
  ```

### 3. `uni/`（跨平台移动端）
- 环境：Node.js >= 14（或使用 HBuilderX）
- 运行：
  ```bash
  cd uni
  npm install
  npm run dev:h5         # H5
  npm run dev:mp-weixin  # 微信小程序
  npm run dev:app        # App
  ```

---

## 已知问题与合并检查备注

1. **端口不一致（`8088` vs `8089`）**：活跃后端运行在 `8089`，但以下上传/媒体地址仍硬编码了 `http://localhost:8088`：
   - `web/src/layout/dashboard.vue`、`web/src/views/goods/GoodsType.vue`
   - `uni/src/pages/details/details.vue`、`uni/src/pages/register/register.vue`、`uni/src/pages/write/write.vue`
2. **`api/` 存在未被引用的旧版重复目录**：根目录 `api/pom.xml` 实际构建的是内层 `shop-base-common/shop-base-common` 与 `shop-base-web/shop-base-web`；外层 `shop-base-common/src` 与 `shop-base-web/src` 为遗留旧代码。
3. **库名大小写**：活跃 `application.yml` 默认库名为 `usedShop`，而 `usedshop.sql` 为小写 `usedshop`，在区分大小写的 Linux MySQL 上需统一。
4. **安全与鉴权现状**：`api/` 暂未配置 CORS、`@Auth` 注解尚未配拦截器/切面、用户密码使用无盐 MD5。
5. **大文件**：`uni/src/static/IMG_6088(20240215-184559).JPG` 约 7.40 MB。
