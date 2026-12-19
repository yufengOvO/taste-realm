# Taste Realm 容器编排部署说明

本目录包含整套 **MySQL + 后端 (`api`) + 管理后台 (`web`) + 移动端 H5 (`uni`)** 的 Docker 多阶段构建与 Docker Compose 编排配置。

## 目录结构

```text
deployment/
├── docker-compose.yml        # 编排文件（mysql / api / web / uni）
├── .env.example              # 环境变量模板（需复制为 .env）
├── docker/
│   ├── api.Dockerfile        # Maven 3.8.8 + Temurin 8 JRE 多阶段构建（非 root 运行）
│   ├── web.Dockerfile        # Node 20 + nginx-unprivileged 1.27 多阶段构建
│   └── uni.Dockerfile        # Node 18 + nginx-unprivileged 1.27 多阶段构建（H5）
├── nginx/
│   ├── web.conf              # 管理后台 SPA 路由、/api（剥离首层前缀）与 /images 反向代理
│   └── uni.conf              # uni-app H5 路由、/api 与 /images 反向代理
├── mysql/
│   └── my.cnf                # UTF8MB4、东八区时区与大包配置
└── scripts/
    └── deploy.sh             # 服务器端安全部署与健康检查脚本
```

## 快速启动

1. 准备环境变量（首次使用请修改数据库密码，勿沿用示例值）：
   ```bash
   cd deployment
   cp .env.example .env   # Windows PowerShell: Copy-Item .env.example .env
   ```
2. 构建并启动全部服务：
   ```bash
   docker compose up -d --build
   ```
3. 查看运行与健康状态：
   ```bash
   docker compose ps
   docker compose logs -f api
   ```

## 默认访问地址

| 服务 | 默认地址 | 说明 |
|---|---|---|
| 管理后台 (`web`) | `http://localhost:8080` | Nginx 同源代理 `/api` 与 `/images` 到后端 |
| 移动端 H5 (`uni`) | `http://localhost:8081` | Nginx 同源代理 `/api` 与 `/images` 到后端 |
| 后端服务 (`api`) | `http://localhost:8088` | Spring Boot API，上传文件持久化在 `api_uploads` 卷 |
| 数据库 (`mysql`) | `127.0.0.1:3306` | 首次启动自动导入 `api/usedshop.sql` 表结构，数据持久化在 `mysql_data` 卷 |

## 常用运维命令

```bash
# 仅重建某个服务（例如改了后端代码）
docker compose up -d --build api

# 停止容器（保留数据库与上传文件卷，安全操作）
docker compose down

# 备份 MySQL 数据库
docker compose exec -T mysql sh -c 'mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" "$MYSQL_DATABASE"' > backup.sql
```

> **注意**：`docker compose down -v` 会删除 `mysql_data` 和 `api_uploads` 持久化卷并导致数据丢失，生产环境切勿误执行。
> 若小程序/App 端需要直接访问后台上传并写入数据库的图片 URL，请将 `deployment/.env` 中的 `WEB_FILE_BASE_URL` 设为公网可访问的 API 域名（如 `https://api.example.com`）后重新构建 `web`。

---

## GitHub Actions CI/CD 自动化

仓库已内置两套工作流：
- **[`.github/workflows/ci.yml`](../.github/workflows/ci.yml)**：在推送到 `main` 或发起 PR 时自动并行执行：
  1. `.env` 防泄露校验、常见密钥正则扫描、`docker-compose.yml` 语法校验、`deploy.sh` 语法检查、多语言 README 断链检查；
  2. 后端 `api/`（JDK 8 + Maven 打包验证）；
  3. 管理后台 `web/`（Node 20 + TypeScript 类型检查与 Vite 构建）；
  4. 移动端 `uni/`（Node 18 + H5 构建验证）。
- **[`.github/workflows/deploy.yml`](../.github/workflows/deploy.yml)**：在 `main` 分支 CI 全部通过后自动触发（也支持在 GitHub Actions 页面手动选择 `all` / `api` / `web` / `uni` 部署），通过 SSH 同步代码并调用 `deployment/scripts/deploy.sh` 重建并校验容器健康状态。

### 配置服务器推送 Secrets

在 GitHub 仓库进入 **Settings → Secrets and variables → Actions → New repository secret**，添加以下变量：

| Secret 名称 | 是否必填 | 说明 |
|---|---|---|
| `SERVER_HOST` | 必填 | 服务器公网 IP 或域名 |
| `SERVER_USER` | 必填 | SSH 登录用户名（如 `ubuntu` / `deploy` / `root`） |
| `SERVER_SSH_KEY` | 必填 | 对应的 SSH 私钥全文（建议专用部署密钥，公钥写入服务器 `~/.ssh/authorized_keys`） |
| `SERVER_DEPLOY_PATH` | 必填 | 服务器上的项目部署绝对路径（如 `/opt/taste-realm`） |
| `SERVER_PORT` | 可选 | SSH 端口，默认 `22` |
| `SERVER_SSH_KNOWN_HOSTS` | 推荐 | 服务器主机指纹（`ssh-keyscan -p <端口> -H <主机>` 的输出）；未填时会自动抓取 |
| `DEPLOY_ENV_FILE` | 可选 | 若填写，部署时会自动写入 `${SERVER_DEPLOY_PATH}/deployment/.env`（权限 `600`）；未填则保留服务器上已手写的 `deployment/.env` |

> **未配置 Secrets 时的行为**：`main` 分支 push 后 `CI` 正常执行；`Deploy to Server` 检测到未填 `SERVER_HOST` 时会自动跳过并输出提示，不会报错标红。

### 服务器首次初始化准备
1. 安装 Docker 与 Docker Compose v2（并可选安装 `rsync` 加速增量同步；未安装时工作流会自动降级为 `tar` 流式传输）。
2. 如未配置 `DEPLOY_ENV_FILE` Secret，先在服务器 `${SERVER_DEPLOY_PATH}/deployment/.env` 中准备好环境变量（可从 `deployment/.env.example` 复制并修改数据库密码）。
3. 将部署公钥加入服务器 `~/.ssh/authorized_keys`，确认对应用户有执行 `docker` 的权限（加入 `docker` 用户组）。
