# PowerShell script para despliegue de la aplicacion demo
Write-Host "Desplegando aplicacion de demostracion en Kubernetes" -ForegroundColor Blue
Write-Host ""

# Construir la imagen Docker
Write-Host "Construyendo imagen de la aplicacion..." -ForegroundColor Yellow
docker build -t demo-app:latest ./app/

if ($LASTEXITCODE -ne 0) {
    Write-Host "Error construyendo la imagen Docker" -ForegroundColor Red
    exit 1
}

# Crear namespace si no existe
Write-Host "Configurando recursos de Kubernetes..." -ForegroundColor Yellow
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -

# Aplicar manifiestos
Write-Host "Desplegando aplicacion..." -ForegroundColor Yellow
kubectl apply -f k8s/demo/

# Esperar a que los pods esten listos
Write-Host "Esperando a que los pods esten listos..." -ForegroundColor Yellow
kubectl wait --for=condition=ready pod -l app=demo-app --timeout=120s

# Mostrar informacion del despliegue
Write-Host ""
Write-Host "Despliegue completado!" -ForegroundColor Green
Write-Host ""
Write-Host "Estado del despliegue:" -ForegroundColor Cyan
kubectl get pods -l app=demo-app
kubectl get services
kubectl get ingress

Write-Host ""
Write-Host "Para acceder a la aplicacion:" -ForegroundColor Cyan
Write-Host "1. Port-forward: kubectl port-forward service/demo-service 8080:80"
Write-Host "2. Luego visita: http://localhost:8080"
Write-Host ""
Write-Host "Utilidades desplegadas:" -ForegroundColor Cyan
Write-Host "- Pod de utilidades: kubectl exec -it system-utils -- /bin/sh"
Write-Host "- SSH disponible en puerto 22"