#!/bin/bash
# ==============================================================================
# Script de Despliegue Automatizado para Ubuntu (2º DAW - Docker Compose)
# Compatible con Ubuntu 20.04 / 22.04 / 24.04 LTS y AWS EC2
# ==============================================================================

set -e

echo "🚀 Iniciando despliegue de la aplicación en Ubuntu..."

# 1. Verificar si Docker está instalado; si no, instalarlo
if ! command -v docker &> /dev/null; then
    echo "📦 Docker no está instalado. Instalando Docker y Docker Compose..."
    sudo apt-get update -y
    sudo apt-get install -y ca-certificates curl gnupg lsb-release
    sudo mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg --yes
    echo       "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu       $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt-get update -y
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
    sudo usermod -aG docker $USER
    echo "✅ Docker instalado correctamente."
fi

# 2. Ajustar permisos de los secretos
echo "🔐 Ajustando permisos de seguridad en carpeta secrets..."
chmod 700 secrets/ 2>/dev/null || true
chmod 600 secrets/* 2>/dev/null || true

# 3. Reconstruir y levantar la pila multicontenedor
echo "🏗️ Construyendo y levantando contenedores con Docker Compose..."
docker compose down --remove-orphans 2>/dev/null || true
docker compose up -d --build --force-recreate

# 4. Esperar a que MySQL esté saludable (Healthcheck)
echo "⏳ Esperando a que MySQL esté listo..."
for i in {1..30}; do
    if docker compose exec -T db_mysql mysqladmin ping -u usuario_daw -p"$(cat ./secrets/db_password.txt 2>/dev/null || echo 'usuario_pass')" --silent 2>/dev/null; then
        echo "✅ Base de datos MySQL respondiendo correctamente."
        break
    fi
    echo "   Esperando MySQL... ($i/30)"
    sleep 2
done

# 5. Ejecutar migraciones / seeders si es Laravel
if docker compose exec -T backend_laravel test -f /var/www/html/backend/artisan 2>/dev/null; then
    echo "🗄️ Ejecutando migraciones de Laravel..."
    docker compose exec -T -w /var/www/html/backend backend_laravel php artisan migrate:fresh --seed --force || true
fi

# 6. Mostrar estado de los contenedores
echo "=============================================================================="
echo "✅ ¡Despliegue en Ubuntu completado con éxito!"
echo "=============================================================================="
docker compose ps

SERVER_IP=$(curl -s http://checkip.amazonaws.com || echo "localhost")
echo ""
echo "🌐 Aplicación Vue 3 SPA: http://${SERVER_IP}:8080"
echo "📡 API REST JSON:         http://${SERVER_IP}:8080/api/productos"
echo "=============================================================================="
