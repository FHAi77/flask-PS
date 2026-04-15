$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Starting Purandsale Application..." -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$MySQLPath = "C:\MySQL\bin\mysqld.exe"
$MySQLDataDir = "C:\MySQL\data"
$MySQLLogFile = "C:\MySQL\logs\error.log"
$FlaskPort = 5050

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Level] $Message"
    Write-Host $logMessage
    Add-Content -Path "C:\app\logs\startup.log" -Value $logMessage -ErrorAction SilentlyContinue
}

if (-not (Test-Path "C:\app\logs")) {
    New-Item -ItemType Directory -Path "C:\app\logs" -Force | Out-Null
}

Write-Log "Checking MySQL installation..."

if (-not (Test-Path $MySQLPath)) {
    Write-Log "MySQL not found at $MySQLPath, initializing..." "WARN"
    C:\MySQL\bin\mysqld.exe --initialize-insecure --console
}

Write-Log "Starting MySQL server..."

$mySqlErrLog = $MySQLLogFile
Start-Process -FilePath $MySQLPath `
    -ArgumentList "--defaults-file=C:\MySQL\my.ini", "--console" `
    -NoNewWindow `
    -RedirectStandardError $mySqlErrLog `
    -PassThru

Write-Log "Waiting for MySQL to be ready..."
$maxWaitSeconds = 60
$waitedSeconds = 0
$mysqlReady = $false

while ($waitedSeconds -lt $maxWaitSeconds) {
    Start-Sleep -Seconds 2
    $waitedSeconds += 2

    $mysqlProcess = Get-Process -Name "mysqld" -ErrorAction SilentlyContinue
    if ($mysqlProcess) {
        try {
            $result = & C:\MySQL\bin\mysql.exe -u root --skip-password -e "SELECT 1" 2>$null
            if ($LASTEXITCODE -eq 0) {
                $mysqlReady = $true
                Write-Log "MySQL is ready!" "SUCCESS"
                break
            }
        } catch {
        }
    }
    Write-Log "Waiting for MySQL... ($waitedSeconds/$maxWaitSeconds)" "INFO"
}

if (-not $mysqlReady) {
    Write-Log "Failed to start MySQL within $maxWaitSeconds seconds" "ERROR"
    exit 1
}

Write-Log "Setting up MySQL database and user..."

& C:\MySQL\bin\mysql.exe -u root --skip-password -e "
    CREATE DATABASE IF NOT EXISTS jxc CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    CREATE USER IF NOT EXISTS 'jxc_user'@'localhost' IDENTIFIED BY 'jxc_password';
    CREATE USER IF NOT EXISTS 'jxc_user'@'%' IDENTIFIED BY 'jxc_password';
    GRANT ALL PRIVILEGES ON jxc.* TO 'jxc_user'@'localhost';
    GRANT ALL PRIVILEGES ON jxc.* TO 'jxc_user'@'%';
    FLUSH PRIVILEGES;
" 2>&1 | Out-Null

Write-Log "Importing database schema..."

if (Test-Path "C:\app\jxc.sql") {
    & C:\MySQL\bin\mysql.exe -u root -pjxc_password jxc < "C:\app\jxc.sql" 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Log "Database schema imported successfully!" "SUCCESS"
    } else {
        Write-Log "Database import may have failed, continuing..." "WARN"
    }
} else {
    Write-Log "jxc.sql not found, skipping database import" "WARN"
}

Write-Log "========================================" -ForegroundColor Green
Write-Log "MySQL is running on port 3306" -ForegroundColor Green
Write-Log "Starting Flask application on port $FlaskPort..." -ForegroundColor Green
Write-Log "========================================" -ForegroundColor Green

$env:FLASK_ENV = "container"
$env:DB_HOST = "127.0.0.1"
$env:DB_PORT = "3306"
$env:DB_NAME = "jxc"
$env:DB_USER = "root"
$env:DB_PASSWORD = "jxc_password"
$env:HOST = "0.0.0.0"
$env:PORT = $FlaskPort

python C:\app\manage.py
