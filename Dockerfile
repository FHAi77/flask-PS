# escape=`
FROM mcr.microsoft.com/windows/servercore:ltsc2022

SHELL ["powershell", "-Command", "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue';"]

WORKDIR C:\\app

ENV PYTHON_VERSION=3.8.10 `
    PYTHON_PIP_VERSION=23.0.1 `
    PYTHONIOENCODING=utf-8 `
    LANG=zh_CN.UTF-8 `
    FLASK_ENV=docker

RUN [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; `
    Invoke-WebRequest -Uri "https://www.python.org/ftp/python/$env:PYTHON_VERSION/python-$env:PYTHON_VERSION-amd64.exe" -OutFile python_installer.exe -UseBasicParsing; `
    Start-Process python_installer.exe -ArgumentList '/quiet', 'InstallAllUsers=1', 'PrependPath=1', 'Include_test=0', 'Include_doc=0', 'Include_launcher=0' -Wait -NoNewWindow; `
    Remove-Item -Force python_installer.exe; `
    $env:Path = [System.Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path', 'User'); `
    python -m pip install --no-cache-dir --upgrade pip==$env:PYTHON_PIP_VERSION;

RUN Set-WinSystemLocale -SystemLocale zh-CN; `
    Set-Culture -CultureInfo zh-CN; `
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8; `
    [Console]::InputEncoding = [System.Text.Encoding]::UTF8;

COPY pyproject.toml .

RUN pip install --no-cache-dir .

COPY . .

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 `
    CMD powershell -Command "try { (Invoke-WebRequest -Uri http://localhost:5050/ -UseBasicParsing -TimeoutSec 5).StatusCode -eq 200 } catch { exit 1 }"

EXPOSE 5050

CMD ["python", "manage.py"]
