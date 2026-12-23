# CivicFix Local Development Launcher (Windows PowerShell)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path

$env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-21.0.13.10002-hotspot"
$env:MAVEN_HOME = "C:\Users\Puttaraja\Tools\apache-maven-3.9.9"
$env:PATH = "$env:JAVA_HOME\bin;$env:MAVEN_HOME\bin;C:\Program Files\MySQL\MySQL Server 8.4\bin;$env:PATH"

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

$mysqlVbs = "C:\Users\Puttaraja\MySQLData\start-mysql-hidden.vbs"

if (-not (Test-PortOpen 3306)) {
    Write-Host "Starting MySQL 8.4 silently on port 3306..." -ForegroundColor Cyan
    if (Get-ScheduledTask -TaskName "CivicFixMySQL84" -ErrorAction SilentlyContinue) {
        Start-ScheduledTask -TaskName "CivicFixMySQL84"
    } elseif (Test-Path $mysqlVbs) {
        Start-Process -FilePath "wscript.exe" -ArgumentList "`"$mysqlVbs`"" -WindowStyle Hidden
    }
    for ($i = 0; $i -lt 40; $i++) {
        if (Test-PortOpen 3306) { break }
        Start-Sleep -Milliseconds 300
    }
}

foreach ($port in 8080, 5173) {
    $pidListening = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty OwningProcess
    if ($pidListening) {
        Stop-Process -Id $pidListening -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 300
    }
}

Write-Host "Starting CivicFix Spring Boot Backend on http://localhost:8080..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "`$env:JAVA_HOME='$env:JAVA_HOME'; `$env:PATH='$env:JAVA_HOME\bin;$env:MAVEN_HOME\bin;' + `$env:PATH; Set-Location '$root\backend'; mvn spring-boot:run"

Write-Host "Starting CivicFix React Vite Frontend on http://localhost:5173..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "Set-Location '$root\frontend'; npm run dev -- --host --port 5173"

Start-Sleep -Seconds 3
Write-Host "Website URL: http://localhost:5173" -ForegroundColor Green
Start-Process "http://localhost:5173"
