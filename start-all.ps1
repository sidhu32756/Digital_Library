Write-Host "============================================" -ForegroundColor Cyan
Write-Host " ARCHIVALIA - Starting All Microservices" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

$base = Split-Path -Parent $MyInvocation.MyCommand.Path

Write-Host "[1/6] Starting Eureka Server (port 8761)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$base\eureka-server'; mvn spring-boot:run" -WindowStyle Normal

Write-Host "Waiting 20 seconds for Eureka to start..." -ForegroundColor Gray
Start-Sleep -Seconds 20

Write-Host "[2/6] Starting API Gateway (port 8080)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$base\api-gateway'; mvn spring-boot:run" -WindowStyle Normal
Start-Sleep -Seconds 10

Write-Host "[3/6] Starting Book Service (port 8081)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$base\book-service'; mvn spring-boot:run" -WindowStyle Normal
Start-Sleep -Seconds 8

Write-Host "[4/6] Starting Borrow Service (port 8082)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$base\borrow-service'; mvn spring-boot:run" -WindowStyle Normal
Start-Sleep -Seconds 8

Write-Host "[5/6] Starting Fine Service (port 8083)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$base\fine-service'; mvn spring-boot:run" -WindowStyle Normal
Start-Sleep -Seconds 5

Write-Host "[6/6] Starting Frontend Web Portal (port 5500)..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "npx -y serve '$base\frontend' --listen 5500 --no-clipboard" -WindowStyle Normal

Write-Host ""
Write-Host "============================================" -ForegroundColor Green
Write-Host " ALL SERVICES STARTED!" -ForegroundColor Green
Write-Host " Web Portal:       http://localhost:5500" -ForegroundColor Green
Write-Host " Eureka Dashboard: http://localhost:8761" -ForegroundColor Green
Write-Host " API Gateway:      http://localhost:8080" -ForegroundColor Green
Write-Host " Swagger UI:       http://localhost:8080/swagger-ui.html" -ForegroundColor Green
Write-Host " Book DB (H2):     http://localhost:8081/h2-console" -ForegroundColor Green
Write-Host " Borrow DB (H2):   http://localhost:8082/h2-console" -ForegroundColor Green
Write-Host " Fine DB (H2):     http://localhost:8083/h2-console" -ForegroundColor Green
Write-Host "============================================" -ForegroundColor Green