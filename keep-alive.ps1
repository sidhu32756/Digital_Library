# ============================================================
# ARCHIVALIA - Keep-Alive Pinger
# Pings all service health endpoints every 2 minutes
# This prevents any idle timeout from killing the services
# ============================================================

$urls = @(
    "http://localhost:8761/actuator/health",   # Eureka
    "http://localhost:8080/actuator/health",   # API Gateway
    "http://localhost:8081/actuator/health",   # Book Service
    "http://localhost:8082/actuator/health",   # Borrow Service
    "http://localhost:8083/actuator/health"    # Fine Service
)

$pingInterval = 120  # seconds (2 minutes)
$iteration = 0

Write-Host "============================================" -ForegroundColor Cyan
Write-Host " ARCHIVALIA Keep-Alive Pinger STARTED" -ForegroundColor Cyan
Write-Host " Pinging all services every $pingInterval seconds" -ForegroundColor Cyan
Write-Host " Press Ctrl+C to stop" -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

while ($true) {
    $iteration++
    $timestamp = Get-Date -Format "HH:mm:ss"
    Write-Host "`n[$timestamp] Ping #$iteration" -ForegroundColor Yellow

    foreach ($url in $urls) {
        try {
            $response = Invoke-WebRequest -Uri $url -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
            $status = ($response.Content | ConvertFrom-Json).status
            Write-Host "  OK   $url -> $status" -ForegroundColor Green
        } catch {
            Write-Host "  WARN $url -> DOWN or not responding" -ForegroundColor Red
        }
    }

    Write-Host "  Next ping in $pingInterval seconds..." -ForegroundColor Gray
    Start-Sleep -Seconds $pingInterval
}
