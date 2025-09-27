# PowerShell script para limpieza
Write-Host "🧹 LIMPIANDO TODOS LOS RECURSOS DEL DEMO" -ForegroundColor Yellow
Write-Host ""

Write-Host "🗑️ Eliminando recursos de demo..." -ForegroundColor Yellow
kubectl delete -f k8s/demo/ --ignore-not-found=true

Write-Host "🗑️ Eliminando recursos seguros..." -ForegroundColor Yellow
kubectl delete -f k8s/secure/ --ignore-not-found=true

Write-Host "🗑️ Eliminando namespace demo-secure..." -ForegroundColor Yellow
kubectl delete namespace demo-secure --ignore-not-found=true

Write-Host "🗑️ Eliminando imágenes Docker..." -ForegroundColor Yellow
docker rmi demo-app:latest --force 2>$null
docker rmi secure-demo:latest --force 2>$null

Write-Host ""
Write-Host "✅ Limpieza completada!" -ForegroundColor Green