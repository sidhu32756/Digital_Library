Write-Host "================================================" -ForegroundColor Cyan
Write-Host " ARCHIVALIA - Starting Inside VS Code Terminal" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

$base = Split-Path -Parent $MyInvocation.MyCommand.Path

# Kill any lingering instances on our ports first
5500, 8080, 8081, 8082, 8083, 8761 | ForEach-Object {
    $p = $_
    $conn = Get-NetTCPConnection -LocalPort $p -ErrorAction SilentlyContinue
    if ($conn) {
        Stop-Process -Id $conn.OwningProcess -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "Starting background jobs..." -ForegroundColor Gray

$j1 = Start-Job -Name "Eureka" -ScriptBlock { Set-Location "$using:base\eureka-server"; mvn spring-boot:run }
Write-Host "-> [1/6] Eureka Server starting (Job ID: $($j1.Id))..." -ForegroundColor Yellow
Start-Sleep -Seconds 18

$j2 = Start-Job -Name "Gateway" -ScriptBlock { Set-Location "$using:base\api-gateway"; mvn spring-boot:run }
Write-Host "-> [2/6] API Gateway starting (Job ID: $($j2.Id))..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

$j3 = Start-Job -Name "BookService" -ScriptBlock { Set-Location "$using:base\book-service"; mvn spring-boot:run }
Write-Host "-> [3/6] Book Service starting (Job ID: $($j3.Id))..." -ForegroundColor Yellow
Start-Sleep -Seconds 8

$j4 = Start-Job -Name "BorrowService" -ScriptBlock { Set-Location "$using:base\borrow-service"; mvn spring-boot:run }
Write-Host "-> [4/6] Borrow Service starting (Job ID: $($j4.Id))..." -ForegroundColor Yellow
Start-Sleep -Seconds 8

$j5 = Start-Job -Name "FineService" -ScriptBlock { Set-Location "$using:base\fine-service"; mvn spring-boot:run }
Write-Host "-> [5/6] Fine Service starting (Job ID: $($j5.Id))..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

$j6 = Start-Job -Name "Frontend" -ScriptBlock { Set-Location "$using:base\frontend"; npx -y serve . --listen 5500 --no-clipboard }
Write-Host "-> [6/6] Frontend starting (Job ID: $($j6.Id))..." -ForegroundColor Yellow
Start-Sleep -Seconds 5

Write-Host ""
Write-Host "================================================" -ForegroundColor Green
Write-Host " ALL SERVICES ARE RUNNING IN VS CODE!" -ForegroundColor Green
Write-Host " Web Portal:       http://localhost:5500" -ForegroundColor Green
Write-Host " Eureka Dashboard: http://localhost:8761" -ForegroundColor Green
Write-Host " API Gateway:      http://localhost:8080" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green
Write-Host "Tip: Run 'Get-Job' to check job status anytime." -ForegroundColor Gray
Write-Host "Tip: Run 'Stop-Job *' if you want to stop all." -ForegroundColor Gray