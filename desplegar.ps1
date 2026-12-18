$ErrorActionPreference = 'Continue'
Write-Host 'Iniciando despliegue de Vue 3 + Vite + Node + Laravel...' -ForegroundColor Cyan
docker compose up -d --build --force-recreate
Write-Host '==================================================' -ForegroundColor Green
Write-Host 'Despliegue completado:' -ForegroundColor Green
Write-Host 'SPA Vue 3:   http://localhost:8080/' -ForegroundColor Cyan
Write-Host 'API REST:    http://localhost:8080/api/productos' -ForegroundColor Cyan
Write-Host 'phpMyAdmin:  http://localhost:8081' -ForegroundColor Cyan
Write-Host '==================================================' -ForegroundColor Green
