# Windows 容器 Dockerfile
# 基础镜像: Windows Server Core LTSC 2022
FROM mcr.microsoft.com/windows/servercore:ltsc2022

# 设置维护者
LABEL maintainer="Agam"
LABEL description="商贸管理系统 - 进销存管理系统"

# 设置环境变量处理中文编码
ENV PYTHONIOENCODING=utf-8
ENV PYTHONUTF8=1
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

# 设置工作目录
WORKDIR C:\\app

# 安装 Python 3.8
# 下载并安装 Python 3.8
RUN powershell -Command \
    $ErrorActionPreference = 'Stop'; \
    Write-Host 'Downloading Python 3.8...'; \
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; \
    Invoke-WebRequest -Uri 'https://www.python.org/ftp/python/3.8.10/python-3.8.10-amd64.exe' -OutFile 'C:\\python-installer.exe'; \
    Write-Host 'Installing Python 3.8...'; \
    Start-Process -FilePath 'C:\\python-installer.exe' -ArgumentList '/quiet InstallAllUsers=1 PrependPath=1 Include_test=0' -Wait; \
    Write-Host 'Cleaning up...'; \
    Remove-Item 'C:\\python-installer.exe' -Force; \
    Write-Host 'Python installation completed.'

# 验证 Python 安装
RUN python --version && pip --version

# 升级 pip
RUN python -m pip install --upgrade pip

# 复制依赖文件
COPY pyproject.toml C:\\app\\

# 安装项目依赖
RUN pip install --no-cache-dir -e .

# 复制项目代码
COPY . C:\\app

# 创建日志目录
RUN mkdir C:\\app\\logs

# 暴露端口
EXPOSE 5050

# 健康检查
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD powershell -Command \
    try { \
        $response = Invoke-WebRequest -Uri 'http://localhost:5050/' -UseBasicParsing -TimeoutSec 5; \
        if ($response.StatusCode -eq 200) { exit 0 } else { exit 1 } \
    } catch { exit 1 }

# 设置环境变量
ENV FLASK_ENV=container
ENV PYTHONPATH=C:\\app

# 启动命令 - 使用 Waitress
CMD ["python", "manage.py"]
