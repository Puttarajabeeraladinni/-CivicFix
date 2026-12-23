# CivicFix VS Code Unified Terminal Runner
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

$jdk = "C:\Program Files\Eclipse Adoptium\jdk-21.0.13.10002-hotspot"
$mvnBin = "C:\Users\Puttaraja\Tools\apache-maven-3.9.9\bin"
$mysqlVbs = "C:\Users\Puttaraja\MySQLData\start-mysql-hidden.vbs"
$npmCmd = "C:\Program Files\nodejs\npm.cmd"

$env:JAVA_HOME = $jdk
$env:PATH = "$jdk\bin;$mvnBin;C:\Program Files\nodejs;$env:PATH"

function Test-PortOpen([int]$Port) {
    $c = New-Object System.Net.Sockets.TcpClient
    try {
        $ar = $c.BeginConnect("127.0.0.1", $Port, $null, $null)
        if ($ar.AsyncWaitHandle.WaitOne(150, $false)) {
            $c.EndConnect($ar)
            return $true
        }
        return $false
    } catch {
        return $false
    } finally {
        $c.Dispose()
    }
}

Write-Host ""
Write-Host "================================================================" -ForegroundColor Cyan
Write-Host "  CivicFix - Starting Full Stack (MySQL + Spring Boot + Vite)" -ForegroundColor Cyan
Write-Host "================================================================" -ForegroundColor Cyan

if (-not (Test-PortOpen 3306)) {
    Write-Host "[1/3] Starting MySQL 8.4 silently on port 3306..." -ForegroundColor Yellow
    if (Get-ScheduledTask -TaskName "CivicFixMySQL84" -ErrorAction SilentlyContinue) {
        Start-ScheduledTask -TaskName "CivicFixMySQL84"
    } else {
        Start-Process -FilePath "wscript.exe" -ArgumentList "`"$mysqlVbs`"" -WindowStyle Hidden
    }
    for ($i = 0; $i -lt 40; $i++) {
        if (Test-PortOpen 3306) { break }
        Start-Sleep -Milliseconds 300
    }
}
Write-Host "[1/3] MySQL 8.4 is listening on localhost:3306 (civicfix_db)." -ForegroundColor Green

foreach ($port in 8080, 5173) {
    $pidListening = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty OwningProcess
    if ($pidListening) {
        Stop-Process -Id $pidListening -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 300
    }
}

Write-Host "[2/3] Starting Vite React Frontend on http://localhost:5173..." -ForegroundColor Yellow
$viteCmd = "cmd.exe /c cd /d `"$root\frontend`" && `"$npmCmd`" run dev -- --host --port 5173"
Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = $viteCmd } | Out-Null

for ($i = 0; $i -lt 40; $i++) {
    if (Test-PortOpen 5173) { break }
    Start-Sleep -Milliseconds 250
}
Write-Host "[2/3] Frontend server is ready at: http://localhost:5173" -ForegroundColor Green

Write-Host "[3/3] Starting Spring Boot Backend on http://localhost:8080..." -ForegroundColor Yellow
Write-Host ""
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkCyan
Write-Host "  OPEN WEBSITE (Ctrl+Click):  http://localhost:5173" -ForegroundColor Cyan
Write-Host "  BACKEND API URL:            http://localhost:8080" -ForegroundColor Cyan
Write-Host "----------------------------------------------------------------" -ForegroundColor DarkCyan
Write-Host ""

Set-Location "$root\backend"
& "$mvnBin\mvn.cmd" spring-boot:run
