# Windows 环境安装说明

## 一、本地开发环境搭建

### 1. 前置要求

- Windows 10 21H2+ / Windows 11 或 Windows Server 2022
- Python 3.8.x (3.8.10 推荐)
- MySQL 8.0+
- Git (可选)

### 2. Python 环境安装

#### 2.1 下载安装 Python 3.8.10

1. 访问 https://www.python.org/downloads/release/python-3810/
2. 下载 `Windows x86-64 executable installer`
3. **重要**：安装时勾选 "Add Python 3.8 to PATH"
4. 选择自定义安装，安装到 `C:\Python38`

#### 2.2 验证安装

```powershell
# 检查 Python 版本
python --version
# 输出: Python 3.8.10

# 检查 pip 版本
pip --version
# 输出: pip 23.0.1 或更高
```

### 3. 项目配置

#### 3.1 克隆/下载项目

```powershell
# 进入工作目录
cd f:\annotate\purandsale
```

#### 3.2 创建虚拟环境（推荐）

```powershell
# 创建虚拟环境
python -m venv .venv

# 激活虚拟环境 (PowerShell)
.venv\Scripts\Activate.ps1

# 激活虚拟环境 (CMD)
.venv\Scripts\activate.bat
```

> **注意**: 如果 PowerShell 提示执行策略错误，请运行：
> ```powershell
> Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
> ```

#### 3.3 安装依赖

```powershell
# 安装运行依赖
pip install .

# 安装开发依赖（代码格式化、检查工具）
pip install .[dev]
```

#### 3.4 环境变量配置

```powershell
# 复制环境变量模板
Copy-Item .env.example .env

# 编辑 .env 文件，修改数据库配置
# DB_USER, DB_PASSWORD, DB_NAME 等
notepad .env
```

### 4. 数据库配置

#### 4.1 安装 MySQL 8.0

1. 下载 MySQL Installer: https://dev.mysql.com/downloads/installer/
2. 安装 MySQL Server 8.0
3. 设置 root 密码
4. 确保 MySQL 服务已启动

#### 4.2 初始化数据库

```powershell
# 登录 MySQL 并创建数据库
mysql -u root -p
# 输入密码后执行:
# CREATE DATABASE jxc CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
# exit;

# 导入数据表结构
mysql -u root -p jxc < jxc.sql
```

### 5. 启动应用

```powershell
# 开发环境启动 (Flask dev server)
python manage.py

# 访问 http://127.0.0.1:5050
```

### 6. 代码规范工具使用

```powershell
# 格式化所有 Python 文件
black .

# 整理 import 顺序
isort .

# 代码检查
flake8 .

# 完整检查流程
isort . && black . && flake8 .
```

---

## 二、Docker 容器环境部署

### 1. 前置要求

- Windows 10 Pro/Enterprise 21H2+ / Windows 11 / Windows Server 2022
- Docker Desktop 4.0+
- 启用 Windows 容器模式

### 2. 安装 Docker Desktop

1. 下载 Docker Desktop: https://www.docker.com/products/docker-desktop/
2. 安装并重启计算机
3. 右键任务栏 Docker 图标 → 选择 "Switch to Windows containers"

### 3. 部署应用

#### 3.1 环境配置

```powershell
# 复制环境变量模板
Copy-Item .env.example .env

# 通常 Docker 环境不需要修改 .env，保持默认即可
```

#### 3.2 容器内原生 MySQL

> ✅ **已实现纯容器化**：MySQL 在 Windows 容器内原生安装，无需宿主机安装 MySQL

#### 3.3 一键启动完整环境

```powershell
# （可选）复制环境变量模板，Docker 环境不需要修改
# Copy-Item .env.example .env

# 构建并启动所有服务（首次构建约 10-15 分钟）
docker-compose up -d

# 查看构建和启动状态
docker-compose ps

# 实时查看启动日志
docker-compose logs -f
```

> **说明**：
> - MySQL 服务：容器内下载安装 MySQL 8.0.36，自动初始化并导入 jxc.sql
> - Web 服务：等待 MySQL 健康检查通过后自动启动
> - 数据持久化：自动创建 named volume 保存 MySQL 数据

#### 3.4 验证部署

1. 等待健康检查通过（约 2-3 分钟）
2. 访问 http://localhost:5050
3. 检查容器状态：
   ```powershell
   # 检查 MySQL 健康状态
   docker inspect --format='{{.State.Health.Status}}' jxc_mysql
   
   # 检查 Web 健康状态
   docker inspect --format='{{.State.Health.Status}}' jxc_web
   ```

#### 3.5 常用命令

```powershell
# 停止服务
docker-compose stop

# 停止并删除容器（保留数据）
docker-compose down

# 停止并删除容器及数据
docker-compose down -v

# 重新构建镜像
docker-compose build --no-cache

# 进入 Web 容器
docker exec -it jxc_web powershell

# 进入 MySQL 容器
docker exec -it jxc_mysql powershell

# 连接容器内 MySQL
docker exec -it jxc_mysql powershell -Command "mysql -u root -p123456"
```

---

## 三、多环境配置说明

| 环境变量 FLASK_ENV | 说明 | Debug | 数据库配置来源 |
|-------------------|------|-------|--------------|
| `development` | 本地开发环境 | ✅ 开启 | .env 中 DB_* 配置 |
| `testing` | 自动化测试环境 | ✅ 开启 | .env 中 DB_* 配置 (jxc_test) |
| `production` | 生产服务器环境 | ❌ 关闭 | 系统环境变量 |
| `docker` | 容器部署环境 | ❌ 关闭 | docker-compose 环境变量 |

---

## 四、常见问题

### Q1: pip 安装依赖慢

```powershell
# 使用清华镜像源
pip config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple
pip install .[dev]
```

### Q2: Docker 构建慢

```powershell
# 设置 Docker 镜像加速
# Docker Settings → Docker Engine:
# {
#   "registry-mirrors": ["https://docker.mirrors.ustc.edu.cn/"]
# }
```

### Q3: 中文乱码问题

- 容器内已默认配置 UTF-8 编码
- 确保 MySQL 连接字符串使用 `charset=utf8mb4`
- 浏览器编码设置为 UTF-8

### Q4: 端口被占用

```powershell
# 查看端口占用
netstat -ano | findstr :5050
netstat -ano | findstr :3306

# 结束占用进程
taskkill /PID <进程ID> /F
```

---

## 五、项目结构

```
purandsale/
├── app/                    # 应用代码
│   ├── admin/             # 后台管理模块
│   ├── home/              # 前台模块
│   ├── static/            # 静态资源
│   ├── templates/         # 模板文件
│   ├── apps.py            # 应用配置入口
│   └── models.py          # 数据模型
├── pyproject.toml         # 依赖管理 & 工具配置
├── .env.example           # 环境变量模板
├── manage.py              # 启动入口
├── Dockerfile             # Windows 容器镜像
├── docker-compose.yml     # 服务编排
├── .dockerignore          # Docker 构建排除规则
└── INSTALL_WINDOWS.md     # 本文档
```
