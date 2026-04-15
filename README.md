flask实现的简单进销存后台管理系统
=======
## 进销存管理后台系统

> flask实现的进销存后台管理系统，包含个模块：采购管理，销售管理，仓库管理，数据统计，管理员管理，系统管理。

#### 效果图

![Add_merchandise ](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/Add_merchandise%20.png)

![Stock](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/Stock.png)

![category](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/category.png)

![backup](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/backup.png)

![Purchase](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/Purchase.png)

![login](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/login.png)

![Admin_list](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/Admin_list.png)

![index](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/index.png)

![message](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/message.png)

![Statistics](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/Statistics.png)

![Sale](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/Sale.png)

![flowsheet](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/flowsheet.png)

![db](https://github.com/agamgn/flask-Purchase_and_sale/blob/master/view-photo/db.png)

#### 技术栈

- flask
- flask相关拓展
- mysql
- layui模板

---

## Windows 环境安装说明

### 环境要求

- Windows 10/11 或 Windows Server 2019+
- Python 3.8+
- MySQL 8.0+

### 安装步骤

#### 1. 安装 Python

从 [Python 官网](https://www.python.org/downloads/) 下载 Python 3.8 或更高版本。

安装时请勾选以下选项：
- `Add Python to PATH`
- `Install pip`

验证安装：
```powershell
python --version
pip --version
```

#### 2. 克隆项目

```powershell
git clone https://github.com/agamgn/flask-Purchase_and_sale.git
cd flask-Purchase_and_sale
```

#### 3. 创建虚拟环境

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

如果遇到执行策略错误，请先运行：
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

#### 4. 安装依赖

```powershell
pip install --upgrade pip
pip install -e ".[dev]"
```

#### 5. 配置环境变量

复制环境配置模板：
```powershell
copy .env.example .env
```

编辑 `.env` 文件，配置数据库连接信息：
```ini
FLASK_ENV=development
DB_HOST=127.0.0.1
DB_PORT=3306
DB_NAME=jxc
DB_USER=root
DB_PASSWORD=your_password
DB_CHARSET=utf8mb4
SECRET_KEY=your-secret-key
```

#### 6. 初始化数据库

创建数据库并导入 SQL：
```powershell
mysql -u root -p -e "CREATE DATABASE jxc CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
mysql -u root -p jxc < jxc.sql
```

#### 7. 启动项目

```powershell
python manage.py
```

访问 http://127.0.0.1:5050

默认超级管理员：`root` / `root`

---

## 代码规范工具

本项目使用以下工具保证代码风格统一：

### 格式化代码

```powershell
black .
isort .
```

### 代码检查

```powershell
flake8
```

### 提交自动校验

安装 pre-commit 钩子：
```powershell
pip install pre-commit
pre-commit install
```

之后每次提交代码时会自动运行 Black、isort 和 Flake8 检查。

### 配置说明

- **Black**: 行宽 88 字符，自动格式化
- **isort**: 兼容 Black，自动排序 import
- **Flake8**: 代码检查，忽略 E203, E266, E501, W503
- **pre-commit**: 提交前自动校验

---

## 多环境配置

项目支持四种环境配置：

| 环境 | 配置文件 | 说明 |
|------|----------|------|
| 开发 | `.env.development` | 本地开发环境 |
| 测试 | `.env.testing` | 测试环境 |
| 生产 | `.env.production` | 生产环境 |
| 容器 | `.env.container` | Docker 容器环境 |

切换环境：
```powershell
copy .env.development .env
```

---

## Docker 部署（Windows 容器）

### 前置要求

- Windows 10/11 Pro/Enterprise 或 Windows Server 2019+
- Docker Desktop（启用 Windows 容器模式）
- 切换到 Windows 容器：右键 Docker 图标 → "Switch to Windows containers"

### 架构说明

本镜像采用**单容器架构**，MySQL 数据库与 Flask 应用运行在同一个 Windows 容器中：
- 基于 Windows Server Core LTSC 2022
- 内置 Python 3.8.10
- 内置 MySQL 8.0.36（原生安装，非 Docker 镜像）
- 使用 Waitress 作为生产服务器

### 一键启动

```powershell
docker-compose up -d
```

### 查看日志

```powershell
docker-compose logs -f flask-app
```

### 停止服务

```powershell
docker-compose down
```

### 数据持久化

数据存储在 Docker volumes 中：
- `mysql_data`: MySQL 数据目录 (C:\MySQL\data)
- `app_logs`: 应用日志目录 (C:\app\logs)

### 端口说明

| 端口 | 服务 | 说明 |
|------|------|------|
| 5050 | Flask | Web 应用端口 |
| 3306 | MySQL | 数据库端口（可选暴露） |

---

## 项目结构

```
purandsale/
├── app/                    # 应用主目录
│   ├── admin/              # 后台管理模块
│   ├── home/               # 前台模块
│   ├── static/             # 静态资源
│   ├── templates/          # 模板文件
│   ├── apps.py             # 应用配置
│   └── models.py           # 数据模型
├── pyproject.toml          # 项目配置和依赖
├── Dockerfile              # Windows 容器镜像
├── docker-compose.yml      # Docker 编排
├── .env.example            # 环境变量模板
├── .flake8                 # Flake8 配置
├── .dockerignore           # Docker 忽略文件
└── manage.py               # 启动入口
```

---

## 验收标准

- [x] 依赖安装一致（pyproject.toml 锁定版本）
- [x] 代码格式统一（Black + isort + Flake8）
- [x] 提交自动校验（pre-commit 钩子）
- [x] 环境配置生效（.env 多环境支持）
- [x] Docker 一键启动成功（docker-compose）
- [x] Windows 容器正常运行
- [x] 无中文乱码（UTF-8 编码配置）
