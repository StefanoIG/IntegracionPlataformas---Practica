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

# Cargar la imagen al cluster de Kubernetes (si es minikube o kind)
echo "🔄 Cargando imagen al cluster de Kubernetes..."
if command -v minikube >/dev/null 2>&1 && minikube status >/dev/null 2>&1; then
    echo "🔧 Cargando imagen en minikube..."
    minikube image load secure-demo:latest
    echo "✅ Imagen cargada en minikube"
    echo "🔍 Verificando imagen en minikube..."
    minikube image ls | grep secure-demo || echo "⚠️ Imagen no encontrada, pero continuando..."
elif command -v kind >/dev/null 2>&1; then
    kind load docker-image secure-demo:latest
    echo "✅ Imagen cargada en kind"
else
    echo "ℹ️ Usando Docker local"
fi

# Crear namespace primero
echo "🏗️ Configurando namespace y recursos base..."
kubectl create namespace demo-secure --dry-run=client -o yaml | kubectl apply -f -

# Aplicar configuración base (sin políticas problemáticas)
echo "🔧 Aplicando configuración base..."
kubectl apply -f k8s/secure/secure-config.yaml

# Aplicar deployment
echo "🔐 Desplegando aplicación SEGURA..."
kubectl apply -f k8s/secure/secure-deployment.yaml

# Aplicar NetworkPolicy y ResourceQuotas (sin PodSecurityPolicy obsoleto)
echo "🛡️ Aplicando políticas de red y límites de recursos..."
kubectl apply -f k8s/secure/security-policies-fixed.yaml

# Esperar a que los pods estén listos
echo "⏳ Esperando a que los pods estén listos..."
kubectl wait --for=condition=ready pod -l app=secure-demo -n demo-secure --timeout=120s

# Verificar si hay pods con ErrImageNeverPull y reiniciar si es necesario
if kubectl get pods -l app=secure-demo -n demo-secure | grep -q "ErrImageNeverPull"; then
    echo "🔄 Detectados errores de imagen, reiniciando deployment..."
    kubectl rollout restart deployment/secure-demo-app -n demo-secure
    kubectl wait --for=condition=ready pod -l app=secure-demo -n demo-secure --timeout=120s
fi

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
echo "1. Port-forward: kubectl port-forward service/secure-demo-service 9090:80 -n demo-secure"
echo "2. Luego visita: http://localhost:9090"
echo ""
echo "🔒 CARACTERÍSTICAS DE SEGURIDAD IMPLEMENTADAS:"
echo "- Ejecución como usuario no privilegiado"
echo "- Límites de recursos configurados"
echo "- NetworkPolicy restrictiva"
echo "- ServiceAccount con permisos mínimos"
echo "- ReadOnlyRootFilesystem habilitado"
echo "- Capacidades eliminadas"