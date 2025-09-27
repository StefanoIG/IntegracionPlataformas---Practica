#!/bin/bash

echo "🧹 LIMPIANDO TODOS LOS RECURSOS DEL DEMO"
echo ""

echo "🗑️ Eliminando recursos de demo..."
kubectl delete -f k8s/demo/ --ignore-not-found=true

echo "🗑️ Eliminando recursos seguros..."
kubectl delete -f k8s/secure/ --ignore-not-found=true

echo "🗑️ Eliminando namespace demo-secure..."
kubectl delete namespace demo-secure --ignore-not-found=true

echo "🗑️ Eliminando imágenes Docker..."
docker rmi demo-app:latest --force 2>/dev/null || true
docker rmi secure-demo:latest --force 2>/dev/null || true

echo ""
echo "✅ Limpieza completada!"