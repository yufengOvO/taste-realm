# Taste Realm（味界探索）

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](../LICENSE)

[简体中文](../README.md) | [English](./README.en.md) | **日本語** | [繁體中文](./README.zh-TW.md)

**Taste Realm（味界探索）** は、Spring Boot バックエンド、Vue 3 管理画面、uni-app マルチプラットフォームクライアント、および Docker Compose によるワンコマンド・コンテナオーケストレーションを統合したフルスタック・レシピプラットフォームのモノレポです（各モジュールの完全な Git コミット履歴を保持しています）。

---

## アーキテクチャとモジュール

| モジュール | 説明 | 技術スタック | デフォルトポート |
|---|---|---|---|
| [`api/`](../api) | バックエンド API・メディアアップロード | Spring Boot 2.4.4 / Java 1.8 / MyBatis-Plus 3.4.2 / Druid / MySQL | `8088` |
| [`web/`](../web) | Web レシピ管理画面 | Vue 3.4 / TypeScript 5.2 / Vite 5.1 / Element Plus / Pinia | `8080` |
| [`uni/`](../uni) | マルチプラットフォームクライアント（H5 / ミニプログラム / App） | Vue 3.2 / uni-app 3.0 / Vite 4.0 / vk-uview-ui / uni-ui | `8081`（H5 コンテナ） |
| [`deployment/`](../deployment) | コンテナイメージ・オーケストレーション設定 | マルチステージ Dockerfile + Docker Compose (`mysql` / `api` / `web` / `uni`) | `8080` / `8081` / `8088` |

### ディレクトリ構成

```text
taste-realm/
├── api/                        # Spring Boot マルチモジュール・バックエンド（usedshop.sql / .env.example 含む）
│   ├── pom.xml
│   ├── usedshop.sql
│   ├── .env.example
│   ├── shop-base-common/
│   └── shop-base-web/
├── web/                        # Vue 3 + TypeScript 管理画面（.env.example 含む）
├── uni/                        # uni-app マルチプラットフォームアプリ（.env.example 含む）
├── deployment/                 # Docker コンテナオーケストレーション
│   ├── docker-compose.yml
│   ├── .env.example
│   ├── README.md
│   ├── docker/                 # api / web / uni 用マルチステージ Dockerfile
│   ├── nginx/                  # web / uni 用リバースプロキシ設定
│   └── mysql/                  # MySQL 文字コード・タイムゾーン設定
├── doc/                        # 多言語 README（EN / JA / ZH-TW）
│   ├── README.en.md
│   ├── README.ja.md
│   └── README.zh-TW.md
├── .dockerignore
├── .gitignore
├── LICENSE
└── README.md                   # 簡体字中国語
```

---

## 方法 1：Docker Compose による一括デプロイ（推奨）

Docker および Docker Compose v2 が必要です。

1. デプロイ用環境変数ファイルをコピーして編集します（**デフォルトのデータベースパスワードは必ず変更してください**）：
   ```bash
   cd deployment
   cp .env.example .env
   ```
2. 全コンテナをビルド・起動します（ヘルスチェックにより `mysql` → `api` → `web` / `uni` の順で起動します）：
   ```bash
   docker compose up -d --build
   ```
3. デフォルトのアクセス先：
   - **管理画面 (`web`)**：`http://localhost:8080`
   - **モバイル H5 (`uni`)**：`http://localhost:8081`
   - **バックエンド API (`api`)**：`http://localhost:8088`
   - **MySQL (`mysql`)**：`127.0.0.1:3306`（初回起動時に `api/usedshop.sql` を自動インポート）

ビルド引数、バックアップ、運用コマンドの詳細は [`deployment/README.md`](../deployment/README.md) を参照してください。

---

## 方法 2：ローカル開発環境での起動

各モジュールは `.env` から環境変数を読み込みます（すべての `.env` ファイルは `.gitignore` で除外されています。実際の認証情報はコミットしないでください）。

### 1. バックエンド (`api/`)
- **動作要件**：JDK 1.8+、Maven 3.6+、MySQL 5.7 / 8.0+
- **データベース初期化**：データベースを作成し、[`api/usedshop.sql`](../api/usedshop.sql)（テーブル定義のみ）をインポートします。
- **環境変数の設定**：`api/.env.example` を `api/.env` にコピーし、接続情報とパスワードを記入します（Spring Boot 2.4 は Java `.properties` 形式で `.env` を読み込むため、**値をクォートで囲まず**、パス区切りには `/` を使用してください）：
  ```env
  SERVER_PORT=8088
  DB_URL=jdbc:mysql://localhost:3306/usedShop?useUnicode=true&characterEncoding=utf8&serverTimezone=GMT%2B8&zeroDateTimeBehavior=convertToNull&useSSL=false
  DB_USERNAME=root
  DB_PASSWORD=your_password
  UPLOAD_PATH=D:/images/
  UPLOAD_LOAD_PATH=file:D://images/
  ```
- **ビルドと起動**：
  ```bash
  cd api
  mvn clean package
  java -jar shop-base-web/shop-base-web/target/shop-base-web-1.0-SNAPSHOT.jar
  ```

### 2. Web 管理画面 (`web/`)
- **動作要件**：Node.js >= 16、npm >= 8
- **環境変数の設定**：`web/.env.example` を `web/.env` にコピーします：
  ```env
  VITE_DEV_PORT=8080
  VITE_API_TARGET=http://localhost:8088
  VITE_API_BASE_URL=/api
  VITE_FILE_BASE_URL=http://localhost:8088
  ```
- **開発サーバーの起動**：
  ```bash
  cd web
  npm install
  npm run dev
  ```

### 3. マルチプラットフォームクライアント (`uni/`)
- **動作要件**：Node.js >= 14（または HBuilderX）
- **環境変数の設定**：`uni/.env.example` を `uni/.env` にコピーします：
  ```env
  VITE_API_BASE_URL=http://localhost:8088
  VITE_FILE_BASE_URL=http://localhost:8088
  ```
- **開発サーバーの起動**：
  ```bash
  cd uni
  npm install
  npm run dev:h5         # H5
  npm run dev:mp-weixin  # WeChat ミニプログラム
  npm run dev:app        # App
  ```

---

## 主な業務モジュール

- **レシピ・カテゴリ管理**：レシピ投稿／審査／公開管理（`/api/goods`）、料理カテゴリ（`/api/category`）、食材カテゴリ（`/api/ingredients`）、トップカルーセル（`/api/swiper`）
- **ユーザー・権限管理**：管理者および RBAC メニュー権限（`/api/sysUser`、`/api/menu`）、モバイルユーザーおよびお気に入り（`/api/wxUser`、`/api/userCollection`）
- **メディアアップロード**：画像・動画アップロード（`/api/upload/uploadImage`）、静的ファイル配信 `/images/**`

---

## 開発時の注意点

- **`api/` モジュール構成**：ルートの `api/pom.xml` が実際にビルドするのは内側の `shop-base-common/shop-base-common` と `shop-base-web/shop-base-web` です。
- **データベース名の大文字・小文字**：`api/usedshop.sql` は小文字の `usedshop` を使用しています。大文字・小文字を区別する Linux 上の MySQL では、`DB_URL` のデータベース名を実際のスキーマ名と一致させてください。
- **クロスクライアントの画像参照**：コンテナ構成では、`web` と `uni`（H5）はデフォルトで Nginx の同一オリジン・リバースプロキシ経由で `/images/**` を配信します。WeChat ミニプログラムやネイティブアプリから管理画面でアップロードされた画像 URL を参照する場合は、`deployment/.env` の `WEB_FILE_BASE_URL` に公開バックエンドのオリジンを設定して `web` を再ビルドしてください。

---

## ライセンス（License）

Copyright © 2026 [yufengOvO](https://github.com/yufengOvO)

本プロジェクトは **[GNU General Public License v3.0 (GPL-3.0)](../LICENSE)** の下で公開されています：
- 本プロジェクトの使用・改変・再配布を行う場合は、**原作者の著作権表示およびクレジット表記を必ず保持**し、変更点を明記する必要があります；
- 本プロジェクトを基にした改変版や派生物を配布する場合は、**同様に GPL-3.0 ライセンスでソースコードを公開**する必要があります；
- 詳細はルートディレクトリの [`LICENSE`](../LICENSE) を参照してください。
