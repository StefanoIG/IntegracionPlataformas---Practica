#!/bin/bash

# Script para desplegar la aplicación de demostración
echo "� Desplegando aplicación de demostración en Kubernetes"
echo ""

# Construir la imagen Docker
echo "📦 Construyendo imagen de la aplicación..."
docker build -t demo-app:latest ./app/

if [ $? -ne 0 ]; then
    echo "❌ Error construyendo la imagen Docker"
    exit 1
fi

# Crear namespace si no existe
echo "🏗️ Configurando recursos de Kubernetes..."
kubectl create namespace default --dry-run=client -o yaml | kubectl apply -f -

# Aplicar manifiestos
echo "🔧 Desplegando aplicación..."
kubectl apply -f k8s/demo/

# Esperar a que los pods estén listos
echo "⏳ Esperando a que los pods estén listos..."
kubectl wait --for=condition=ready pod -l app=demo-app --timeout=120s

# Mostrar información del despliegue
echo ""
echo "✅ Despliegue completado!"
echo ""
echo "📋 Estado del despliegue:"
kubectl get pods -l app=demo-app
kubectl get services
kubectl get ingress

echo ""
echo "🌐 Para acceder a la aplicación:"
echo "1. Port-forward: kubectl port-forward service/demo-service 8080:80"
echo "2. Luego visita: http://localhost:8080"
echo ""
echo "� Utilidades desplegadas:"
echo "- Pod de utilidades: kubectl exec -it system-utils -- /bin/sh"
echo "- SSH disponible en puerto 22"