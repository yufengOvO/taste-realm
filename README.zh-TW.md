# Taste Realm（味界探索）

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](./LICENSE)

[简体中文](./README.md) | [English](./README.en.md) | [日本語](./README.ja.md) | **繁體中文**

**味界探索**全端食譜平台 Monorepo，整合後端服務、Web 管理後台、uni-app 跨平台用戶端以及 Docker Compose 一鍵容器編排，保留各子模組完整的 Git 提交歷史。

---

## 專案架構與模組

| 模組 | 說明 | 技術堆疊 | 預設埠號 |
|---|---|---|---|
| [`api/`](./api) | 後端 API 與檔案上傳服務 | Spring Boot 2.4.4 / Java 1.8 / MyBatis-Plus 3.4.2 / Druid / MySQL | `8088` |
| [`web/`](./web) | Web 食譜管理後台 | Vue 3.4 / TypeScript 5.2 / Vite 5.1 / Element Plus / Pinia | `8080` |
| [`uni/`](./uni) | 跨平台用戶端（H5 / 小程式 / App） | Vue 3.2 / uni-app 3.0 / Vite 4.0 / vk-uview-ui / uni-ui | `8081`（H5 容器） |
| [`deployment/`](./deployment) | 容器映像與編排設定 | Multi-stage Dockerfiles + Docker Compose (`mysql` / `api` / `web` / `uni`) | `8080` / `8081` / `8088` |

### 目錄結構

```text
taste-realm/
├── api/                        # Spring Boot 多模組後端（含 usedshop.sql 與 .env.example）
│   ├── pom.xml
│   ├── usedshop.sql
│   ├── .env.example
│   ├── shop-base-common/
│   └── shop-base-web/
├── web/                        # Vue 3 + TypeScript 管理後台（含 .env.example）
├── uni/                        # uni-app 跨平台應用（含 .env.example）
├── deployment/                 # Docker 容器編排
│   ├── docker-compose.yml
│   ├── .env.example
│   ├── README.md
│   ├── docker/                 # api / web / uni 多階段 Dockerfile
│   ├── nginx/                  # web / uni 反向代理設定
│   └── mysql/                  # MySQL 字元集與時區設定
├── .dockerignore
├── .gitignore
├── LICENSE
├── README.md                   # 簡體中文文件
├── README.en.md                # English documentation
├── README.ja.md                # 日本語ドキュメント
└── README.zh-TW.md             # 繁體中文文件
```

---

## 方式一：Docker Compose 一鍵部署（推薦）

需安裝 Docker 與 Docker Compose v2。

1. 複製並編輯部署環境變數（**請務必修改預設資料庫密碼**）：
   ```bash
   cd deployment
   cp .env.example .env
   ```
2. 建置並啟動全部容器（透過健康檢查依序就緒：`mysql` → `api` → `web` / `uni`）：
   ```bash
   docker compose up -d --build
   ```
3. 預設存取位址：
   - **管理後台 (`web`)**：`http://localhost:8080`
   - **行動端 H5 (`uni`)**：`http://localhost:8081`
   - **後端 API (`api`)**：`http://localhost:8088`
   - **MySQL (`mysql`)**：`127.0.0.1:3306`（首次啟動自動匯入 `api/usedshop.sql`）

更多建置參數、備份與維運說明請參閱 [`deployment/README.md`](./deployment/README.md)。

---

## 方式二：本機開發環境啟動

各模組皆透過 `.env` 管理環境變數（所有 `.env` 檔案已由 `.gitignore` 忽略，請勿提交真實金鑰與密碼）。

### 1. 後端 (`api/`)
- **環境需求**：JDK 1.8+、Maven 3.6+、MySQL 5.7 / 8.0+
- **初始化資料庫**：建立資料庫並匯入 [`api/usedshop.sql`](./api/usedshop.sql)（僅含資料表結構）
- **設定環境變數**：複製 `api/.env.example` 為 `api/.env` 並填寫真實資料庫連線與密碼（Spring Boot 2.4 原生以 Java `.properties` 格式載入 `.env`，**數值請勿加上引號**，路徑請使用 `/`）：
  ```env
  SERVER_PORT=8088
  DB_URL=jdbc:mysql://localhost:3306/usedShop?useUnicode=true&characterEncoding=utf8&serverTimezone=GMT%2B8&zeroDateTimeBehavior=convertToNull&useSSL=false
  DB_USERNAME=root
  DB_PASSWORD=your_password
  UPLOAD_PATH=D:/images/
  UPLOAD_LOAD_PATH=file:D://images/
  ```
- **編譯與啟動**：
  ```bash
  cd api
  mvn clean package
  java -jar shop-base-web/shop-base-web/target/shop-base-web-1.0-SNAPSHOT.jar
  ```

### 2. Web 管理後台 (`web/`)
- **環境需求**：Node.js >= 16、npm >= 8
- **設定環境變數**：複製 `web/.env.example` 為 `web/.env`：
  ```env
  VITE_DEV_PORT=8080
  VITE_API_TARGET=http://localhost:8088
  VITE_API_BASE_URL=/api
  VITE_FILE_BASE_URL=http://localhost:8088
  ```
- **啟動開發伺服器**：
  ```bash
  cd web
  npm install
  npm run dev
  ```

### 3. 跨平台行動端 (`uni/`)
- **環境需求**：Node.js >= 14（或使用 HBuilderX）
- **設定環境變數**：複製 `uni/.env.example` 為 `uni/.env`：
  ```env
  VITE_API_BASE_URL=http://localhost:8088
  VITE_FILE_BASE_URL=http://localhost:8088
  ```
- **啟動開發伺服器**：
  ```bash
  cd uni
  npm install
  npm run dev:h5         # H5
  npm run dev:mp-weixin  # 微信小程式
  npm run dev:app        # App
  ```

---

## 核心業務模組

- **食譜與分類**：食譜發布／審核／上下架（`/api/goods`）、菜系分類（`/api/category`）、食材分類（`/api/ingredients`）、首頁輪播（`/api/swiper`）
- **使用者與權限**：後台管理員與 RBAC 選單權限（`/api/sysUser`、`/api/menu`）、行動端使用者與收藏（`/api/wxUser`、`/api/userCollection`）
- **媒體上傳**：圖片與影片上傳介面（`/api/upload/uploadImage`），靜態資源對應至 `/images/**`

---

## 開發注意事項

- **`api/` 模組目錄**：根目錄 `api/pom.xml` 實際建置的是內層 `shop-base-common/shop-base-common` 與 `shop-base-web/shop-base-web`。
- **資料庫名稱大小寫**：`api/usedshop.sql` 使用小寫庫名 `usedshop`，在區分大小寫的 Linux MySQL 環境中，請確認 `DB_URL` 中的資料庫名稱與實際一致。
- **跨平台圖片存取**：容器部署模式下，`web` 與 `uni`（H5）預設透過 Nginx 同源反向代理存取 `/images/**`；若微信小程式或原生 App 需讀取後台寫入資料庫的圖片位址，請將 `deployment/.env` 中的 `WEB_FILE_BASE_URL` 設為對外可存取的後端網域後重新建置 `web`。

---

## 開源授權（License）

Copyright © 2026 [yufengOvO](https://github.com/yufengOvO)

本專案採用 **[GNU General Public License v3.0 (GPL-3.0)](./LICENSE)** 開源授權條款：
- 使用、修改或再散佈本專案時，**必須保留原作者版權與署名聲明**，並清楚標示所作修改；
- 基於本專案修改或二次開發並對外散佈時，**衍生作品必須同樣以 GPL-3.0 條款開源**；
- 完整條款請參閱根目錄 [`LICENSE`](./LICENSE) 檔案。
