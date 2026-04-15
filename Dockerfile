# escape=`
# Windows 容器 Dockerfile
# 基础镜像: Windows Server Core LTSC 2022
FROM mcr.microsoft.com/windows/servercore:ltsc2022

LABEL maintainer="Agam"
LABEL description="Flask 商贸管理系统 - Windows 容器版本 (含 MySQL)"

ENV PYTHON_VERSION=3.8.10
ENV PYTHON_INSTALL_DIR=C:\Python38
ENV MYSQL_VERSION=8.0.36
ENV MYSQL_INSTALL_DIR=C:\MySQL
ENV MYSQL_DATA_DIR=C:\MySQL\data

WORKDIR C:\app

RUN powershell -Command `
    $ErrorActionPreference = 'Stop'; `
    Write-Host 'Downloading Python...'; `
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; `
    Invoke-WebRequest -Uri "https://www.python.org/ftp/python/$env:PYTHON_VERSION/python-$env:PYTHON_VERSION-amd64.exe" -OutFile "python-installer.exe"; `
    Write-Host 'Installing Python...'; `
    Start-Process -FilePath "python-installer.exe" -ArgumentList "/quiet InstallAllUsers=1 PrependPath=1 TargetDir=$env:PYTHON_INSTALL_DIR" -Wait; `
    Write-Host 'Cleaning up...'; `
    Remove-Item "python-installer.exe" -Force

RUN powershell -Command `
    $env:Path = [System.Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path', 'User'); `
    Write-Host 'Upgrading pip...'; `
    python -m pip install --upgrade pip

RUN powershell -Command `
    $ErrorActionPreference = 'Stop'; `
    Write-Host 'Downloading MySQL...'; `
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; `
    $mysqlUrl = "https://dev.mysql.com/get/Downloads/MySQL-8.0/mysql-$env:MYSQL_VERSION-winx64.zip"; `
    Invoke-WebRequest -Uri $mysqlUrl -OutFile "C:\mysql.zip"; `
    Write-Host 'Extracting MySQL...'; `
    Expand-Archive -Path "C:\mysql.zip" -DestinationPath "C:\" -Force; `
    Rename-Item -Path "C:\mysql-$env:MYSQL_VERSION-winx64" -NewName "MySQL"; `
    Remove-Item "C:\mysql.zip" -Force; `
    Write-Host 'MySQL installed to C:\MySQL'

RUN powershell -Command `
    $env:Path = [System.Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path', 'User'); `
    Write-Host 'Installing Visual C++ Redistributable...'; `
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; `
    Invoke-WebRequest -Uri "https://aka.ms/vs/17/release/vc_redist.x64.exe" -OutFile "C:\vc_redist.exe"; `
    Start-Process -FilePath "C:\vc_redist.exe" -ArgumentList "/quiet /install" -Wait; `
    Remove-Item "C:\vc_redist.exe" -Force

COPY pyproject.toml C:\app\

RUN powershell -Command `
    $env:Path = [System.Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path', 'User'); `
    Write-Host 'Installing dependencies...'; `
    pip install --no-cache-dir -e .

COPY . C:\app

RUN powershell -Command `
    Write-Host 'Setting up Chinese encoding...'; `
    [System.IO.File]::WriteAllText('C:\app\encoding.conf', 'UTF-8', [System.Text.Encoding]::UTF8)

ENV PYTHONIOENCODING=utf-8
ENV PYTHONUTF8=1
ENV LANG=C.UTF-8
ENV FLASK_ENV=container
ENV PATH="C:\MySQL\bin;${PATH}"

RUN powershell -Command `
    Write-Host 'Creating MySQL directories...'; `
    New-Item -ItemType Directory -Path "C:\MySQL\data" -Force | Out-Null; `
    New-Item -ItemType Directory -Path "C:\MySQL\logs" -Force | Out-Null

COPY my.ini C:\MySQL\my.ini

RUN powershell -Command `
    Write-Host 'Initializing MySQL database...'; `
    C:\MySQL\bin\mysqld.exe --initialize-insecure --console; `
    Write-Host 'MySQL initialized successfully'

EXPOSE 5050 3306

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=3 `
    CMD powershell -Command "try { Invoke-WebRequest -Uri http://localhost:5050/ -UseBasicParsing -TimeoutSec 5 | Out-Null; exit 0 } catch { exit 1 }"

CMD ["powershell", "-ExecutionPolicy", "Bypass", "-File", "C:\\app\\start.ps1"]
