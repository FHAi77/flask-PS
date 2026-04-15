$ErrorActionPreference = 'Continue'

$mysqlPath = "C:\mysql\bin"
$rootPassword = $env:MYSQL_ROOT_PASSWORD
$database = $env:MYSQL_DATABASE

Write-Host "=========================================="
Write-Host "MySQL Windows Container Initialization"
Write-Host "=========================================="

Write-Host "[1/4] Starting MySQL server..."
Start-Process -FilePath "$mysqlPath\mysqld.exe" -ArgumentList "--defaults-file=C:\mysql\my.ini", "--console" -NoNewWindow -RedirectStandardOutput "C:\mysql\logs\mysql_stdout.log" -RedirectStandardError "C:\mysql\logs\mysql_stderr.log"

Write-Host "[2/4] Waiting for MySQL to start (this may take 60-90 seconds)..."
$maxAttempts = 120
$attempt = 0
$started = $false

while ($attempt -lt $maxAttempts) {
    try {
        $result = & "$mysqlPath\mysqladmin.exe" ping -u root 2>&1
        if ($result -match "alive") {
            Write-Host "MySQL is running!"
            $started = $true
            break
        }
    } catch {}
    Start-Sleep -Seconds 2
    $attempt++
    if ($attempt % 15 -eq 0) {
        Write-Host "Still waiting... ($attempt/$maxAttempts)"
    }
}

if (-not $started) {
    Write-Host "ERROR: MySQL failed to start within timeout."
    Get-Content "C:\mysql\logs\mysql_stderr.log" -ErrorAction SilentlyContinue
    exit 1
}

Start-Sleep -Seconds 5

Write-Host "[3/4] Setting root password..."
& "$mysqlPath\mysql.exe" -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '$rootPassword'; FLUSH PRIVILEGES;" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "Root password set successfully."
} else {
    Write-Host "Warning: Could not set root password (may already be set)"
}

if ($database) {
    Write-Host "[4/4] Creating database: $database"
    & "$mysqlPath\mysql.exe" -u root -p"$rootPassword" -e "CREATE DATABASE IF NOT EXISTS \`$database\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Database '$database' created successfully."
    }
}

Write-Host "=========================================="
Write-Host "MySQL initialization completed!"
Write-Host "Ready to accept connections on port 3306"
Write-Host "=========================================="

while ($true) {
    Start-Sleep -Seconds 60
    $health = & "$mysqlPath\mysqladmin.exe" ping -u root -p"$rootPassword" 2>&1
    if ($health -notmatch "alive") {
        Write-Host "WARNING: MySQL health check failed!"
    }
}
