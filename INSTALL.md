# Windows 环境安装说明

## 目录
- [系统要求](#系统要求)
- [安装步骤](#安装步骤)
- [配置说明](#配置说明)
- [运行项目](#运行项目)
- [代码规范工具](#代码规范工具)
- [Docker 部署](#docker-部署)
- [常见问题](#常见问题)

---

## 系统要求

- **操作系统**: Windows 10/11 或 Windows Server 2019/2022
- **Python**: 3.8 或更高版本
- **数据库**: MySQL 5.7+ 或 MySQL 8.0+
- **Docker** (可选): Docker Desktop for Windows (支持 Windows 容器)

---

## 安装步骤

### 1. 安装 Python 3.8

#### 方法一：官网下载安装
1. 访问 [Python 官网](https://www.python.org/downloads/)
2. 下载 Python 3.8.x Windows 安装包
3. 运行安装程序，**务必勾选 "Add Python to PATH"**
4. 验证安装：
   ```powershell
   python --version
   pip --version
   ```

#### 方法二：使用 Chocolatey (推荐)
```powershell
# 安装 Chocolatey (如果未安装)
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# 安装 Python
choco install python38 -y
```

### 2. 创建虚拟环境

```powershell
# 进入项目目录
cd f:\annotate\purandsale

# 创建虚拟环境
python -m venv venv

# 激活虚拟环境
.\venv\Scripts\Activate.ps1

# 如果遇到执行策略问题，运行以下命令：
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### 3. 安装项目依赖

```powershell
# 升级 pip
python -m pip install --upgrade pip

# 安装项目依赖（运行依赖）
pip install -e .

# 安装开发依赖（可选，用于代码规范检查）
pip install -e ".[dev]"
```

### 4. 安装 MySQL

#### 方法一：官网下载安装
1. 访问 [MySQL 官网](https://dev.mysql.com/downloads/mysql/)
2. 下载 MySQL Community Server
3. 运行安装程序，设置 root 密码
4. 创建数据库：
   ```sql
   CREATE DATABASE purandsale CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```

#### 方法二：使用 Chocolatey
```powershell
choco install mysql -y
```

### 5. 导入数据库

```powershell
# 使用 MySQL 命令行导入
mysql -u root -p purandsale < jxc.sql

# 或者在 MySQL 命令行中执行
mysql> source f:/annotate/purandsale/jxc.sql
```

---

## 配置说明

### 1. 环境变量配置

```powershell
# 复制环境变量模板
copy .env.example .env

# 编辑 .env 文件，修改以下配置：
```

编辑 `.env` 文件内容：
```ini
# 环境类型
FLASK_ENV=development

# 数据库配置
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=purandsale
DB_USER=root
DB_PASSWORD=你的数据库密码
DB_CHARSET=utf8mb4

# Flask 密钥（生产环境请使用强随机密钥）
SECRET_KEY=your-secret-key-here

# 邮件配置（可选）
MAIL_SERVER=smtp.163.com
MAIL_PORT=465
MAIL_USE_SSL=True
MAIL_USERNAME=your-email@163.com
MAIL_PASSWORD=your-email-password
```

### 2. 多环境配置

项目支持以下环境：
- `development` - 开发环境（默认）
- `testing` - 测试环境
- `production` - 生产环境
- `container` - 容器环境

切换环境：
```powershell
# 在 .env 文件中设置
FLASK_ENV=development  # 开发环境
FLASK_ENV=production   # 生产环境
```

---

## 运行项目

### 开发环境运行

```powershell
# 确保虚拟环境已激活
.\venv\Scripts\Activate.ps1

# 运行开发服务器
python manage.py

# 访问应用
# 浏览器打开 http://127.0.0.1:5050
```

### 生产环境运行

```powershell
# 设置环境变量
$env:FLASK_ENV="production"

# 运行生产服务器（使用 Waitress）
python manage.py
```

---

## 代码规范工具

### 安装开发依赖

```powershell
pip install -e ".[dev]"
```

### 代码格式化

```powershell
# 使用 Black 格式化代码
black .

# 使用 isort 整理 import
isort .
```

### 代码检查

```powershell
# 使用 Flake8 检查代码
flake8 .

# 检查特定文件
flake8 app/apps.py
```

### Git 提交自动检查（pre-commit）

```powershell
# 安装 pre-commit hooks
pre-commit install

# 手动运行所有检查
pre-commit run --all-files
```

提交代码时会自动运行代码格式化和检查，确保代码风格统一。

### 一键格式化和检查

```powershell
# 格式化
black . && isort .

# 检查
flake8 .
```

---

## Docker 部署

### 前置条件

1. 安装 [Docker Desktop for Windows](https://www.docker.com/products/docker-desktop)
2. 切换到 Windows 容器模式：
   - 右键点击系统托盘中的 Docker 图标
   - 选择 "Switch to Windows containers..."

### 构建和运行

```powershell
# 构建镜像
docker build -t purandsale:latest .

# 运行容器（需要先配置数据库）
docker run -d `
    -p 5050:5050 `
    -e DB_HOST=host.docker.internal `
    -e DB_PORT=3306 `
    -e DB_NAME=purandsale `
    -e DB_USER=root `
    -e DB_PASSWORD=your-password `
    --name purandsale-app `
    purandsale:latest
```

### 使用 Docker Compose（推荐）

```powershell
# 一键启动完整环境（Flask + MySQL）
docker-compose up -d

# 查看日志
docker-compose logs -f

# 停止服务
docker-compose down

# 停止并删除数据卷
docker-compose down -v
```

### Docker 常用命令

```powershell
# 查看运行中的容器
docker ps

# 查看容器日志
docker logs purandsale-app

# 进入容器
docker exec -it purandsale-app powershell

# 检查容器健康状态
docker inspect --format='{{.State.Health.Status}}' purandsale-app
```

---

## 常见问题

### 1. PowerShell 执行策略问题

**问题**: 无法运行脚本，提示执行策略限制

**解决方案**:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### 2. pip 安装速度慢

**解决方案**: 使用国内镜像源
```powershell
pip install -e . -i https://pypi.tuna.tsinghua.edu.cn/simple
```

永久配置：
```powershell
pip config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple
```

### 3. MySQL 连接问题

**问题**: 无法连接到 MySQL

**解决方案**:
1. 确认 MySQL 服务正在运行
2. 检查 `.env` 文件中的数据库配置
3. 确认用户名和密码正确
4. 检查防火墙设置

```powershell
# 测试数据库连接
mysql -h 127.0.0.1 -u root -p
```

### 4. 中文乱码问题

**解决方案**:
1. 确保数据库使用 `utf8mb4` 字符集
2. 确保 `.env` 中设置了 `DB_CHARSET=utf8mb4`
3. Docker 容器已配置 `PYTHONIOENCODING=utf-8`

### 5. Docker Windows 容器问题

**问题**: 无法拉取 Windows 基础镜像

**解决方案**:
1. 确保使用 Windows 容器模式
2. 确保 Windows 版本兼容（需要 Windows 10 21H2 或更高版本）
3. 检查 Docker Desktop 设置

### 6. 端口被占用

**问题**: 5050 端口被占用

**解决方案**:
```powershell
# 查看端口占用
netstat -ano | findstr :5050

# 修改 .env 中的端口配置
PORT=8080
```

---

## 验收检查清单

- [ ] Python 3.8 已安装
- [ ] 虚拟环境已创建并激活
- [ ] 依赖已安装 (`pip install -e .`)
- [ ] 开发依赖已安装 (`pip install -e ".[dev]"`)
- [ ] MySQL 已安装并运行
- [ ] 数据库已创建并导入数据
- [ ] `.env` 文件已配置
- [ ] 应用可以正常启动
- [ ] 代码格式化工具可用 (`black .`)
- [ ] 代码检查工具可用 (`flake8 .`)
- [ ] pre-commit hooks 已安装 (`pre-commit install`)
- [ ] Docker 容器可以正常构建和运行
- [ ] 应用无中文乱码问题

---

## 技术支持

如有问题，请检查：
1. Python 版本是否正确
2. 所有依赖是否已安装
3. 数据库连接配置是否正确
4. 环境变量是否已正确设置
