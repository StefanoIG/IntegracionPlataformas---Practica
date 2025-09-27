# PowerShell script para despliegue seguro
Write-Host "🔒 DESPLEGANDO APLICACIÓN SEGURA" -ForegroundColor Green
Write-Host ""

# Construir la imagen Docker (versión segura)
Write-Host "📦 Construyendo imagen Docker segura..." -ForegroundColor Yellow
docker build -f ./app/Dockerfile.secure -t secure-demo:latest ./app/

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Error construyendo la imagen Docker" -ForegroundColor Red
    exit 1
}

# Aplicar manifiestos seguros
Write-Host "🔐 Desplegando aplicación SEGURA..." -ForegroundColor Yellow
kubectl apply -f k8s/secure/

# Esperar a que los pods estén listos
Write-Host "⏳ Esperando a que los pods estén listos..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app=secure-demo -n demo-secure --timeout=120s

# Mostrar información del despliegue
Write-Host ""
Write-Host "✅ Despliegue seguro completado!" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Información del despliegue:" -ForegroundColor Cyan
kubectl get pods -l app=secure-demo -n demo-secure
kubectl get services -n demo-secure
kubectl get networkpolicies -n demo-secure

Write-Host ""
Write-Host "🌐 Para acceder a la aplicación:" -ForegroundColor Cyan
Write-Host "1. Port-forward: kubectl port-forward service/secure-demo-service 8080:80 -n demo-secure"
Write-Host "2. Luego visita: http://localhost:8080"
Write-Host ""
Write-Host "🔒 CARACTERÍSTICAS DE SEGURIDAD IMPLEMENTADAS:" -ForegroundColor Green
Write-Host "- Ejecución como usuario no privilegiado"
Write-Host "- Límites de recursos configurados"
Write-Host "- NetworkPolicy restrictiva"
Write-Host "- ServiceAccount con permisos mínimos"
Write-Host "- ReadOnlyRootFilesystem habilitado"
Write-Host "- Capacidades eliminadas"