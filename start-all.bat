@echo off
echo =====================================================
echo  ARCHIVALIA - Starting All Microservices
echo  Order: Eureka -> Gateway -> Book -> Borrow -> Fine
echo =====================================================

echo [1/5] Starting Eureka Server (port 8761)...
start "Eureka Server" cmd /k "cd /d eureka-server && mvn spring-boot:run"
timeout /t 15 /nobreak

echo [2/5] Starting API Gateway (port 8080)...
start "API Gateway" cmd /k "cd /d api-gateway && mvn spring-boot:run"
timeout /t 10 /nobreak

echo [3/5] Starting Book Service (port 8081)...
start "Book Service" cmd /k "cd /d book-service && mvn spring-boot:run"
timeout /t 10 /nobreak

echo [4/5] Starting Borrow Service (port 8082)...
start "Borrow Service" cmd /k "cd /d borrow-service && mvn spring-boot:run"
timeout /t 10 /nobreak

echo [5/5] Starting Fine Service (port 8083)...
start "Fine Service" cmd /k "cd /d fine-service && mvn spring-boot:run"

echo.
echo =====================================================
echo  ALL SERVICES STARTED! Open these in your browser:
echo  Eureka Dashboard: http://localhost:8761
echo  API Gateway:      http://localhost:8080
echo  Swagger UI:       http://localhost:8080/swagger-ui.html
echo  Book Service H2:  http://localhost:8081/h2-console
echo =====================================================
pause
