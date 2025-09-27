#!/bin/bash

# Script para desplegar la aplicación segura
echo "🔒 DESPLEGANDO APLICACIÓN SEGURA"
echo ""

# Construir la imagen Docker (versión segura)
echo "📦 Construyendo imagen Docker segura..."
docker build -t secure-demo:latest ./app/

if [ $? -ne 0 ]; then
    echo "❌ Error construyendo la imagen Docker"
    exit 1
fi

# Aplicar manifiestos seguros
echo "🔐 Desplegando aplicación SEGURA..."
kubectl apply -f k8s/secure/

# Esperar a que los pods estén listos
echo "⏳ Esperando a que los pods estén listos..."
kubectl wait --for=condition=ready pod -l app=secure-demo -n demo-secure --timeout=120s

# Mostrar información del despliegue
echo ""
echo "✅ Despliegue seguro completado!"
echo ""
echo "📋 Información del despliegue:"
kubectl get pods -l app=secure-demo -n demo-secure
kubectl get services -n demo-secure
kubectl get networkpolicies -n demo-secure

echo ""
echo "🌐 Para acceder a la aplicación:"
echo "1. Port-forward: kubectl port-forward service/secure-demo-service 8080:80 -n demo-secure"
echo "2. Luego visita: http://localhost:8080"
echo ""
echo "🔒 CARACTERÍSTICAS DE SEGURIDAD IMPLEMENTADAS:"
echo "- Ejecución como usuario no privilegiado"
echo "- Límites de recursos configurados"
echo "- NetworkPolicy restrictiva"
echo "- ServiceAccount con permisos mínimos"
echo "- ReadOnlyRootFilesystem habilitado"
echo "- Capacidades eliminadas"