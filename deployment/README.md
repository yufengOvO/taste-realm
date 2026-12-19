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
└── mysql/
    └── my.cnf                # UTF8MB4、东八区时区与大包配置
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
