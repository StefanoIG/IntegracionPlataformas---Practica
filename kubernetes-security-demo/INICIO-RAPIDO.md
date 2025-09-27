# 🚀 Inicio Rápido - Kubernetes Demo

## Prerrequisitos

Antes de comenzar, asegúrate de tener instalado:

- **Docker Desktop** (con Kubernetes habilitado)
- **kubectl** configurado y funcionando
- **PowerShell** (en Windows) o **Bash** (en Linux/Mac)

## Verificación de Prerrequisitos

```powershell
# Verificar Docker
docker --version

# Verificar Kubernetes
kubectl version --client

# Verificar cluster (debe mostrar nodos)
kubectl get nodes
```

## 🎯 Pasos para Iniciar el Proyecto

### 1. Navegar al Directorio del Proyecto
```powershell
cd "C:\Users\StefanoIG\Desktop\Maholy\kubernetes-security-demo"
```

### 2. Desplegar la Aplicación Demo

**En Windows (PowerShell):**
```powershell
.\deploy-demo.ps1
```

**En Linux/Mac (Bash):**
```bash
chmod +x *.sh
./deploy-demo.sh
```

### 3. Acceder a la Aplicación

Una vez desplegada, ejecutar:
```powershell
kubectl port-forward service/demo-service 8080:80
```

Luego abrir en el navegador: **http://localhost:8080**

### 4. Explorar los Recursos Desplegados

```powershell
# Ver todos los recursos
kubectl get all

# Ver pods en detalle
kubectl get pods -o wide

# Ver configuraciones
kubectl get configmaps
kubectl get secrets

# Inspeccionar un pod específico
kubectl describe pod <nombre-del-pod>
```

### 5. Investigar la Aplicación

En la aplicación web puedes probar:

1. **System Information** - Ver información del sistema
2. **System Diagnostics** - Ejecutar comandos de diagnóstico
3. **Configuration Viewer** - Ver archivos de configuración

### 6. Explorar con kubectl

```powershell
# Acceder al pod principal
kubectl exec -it <nombre-pod-demo-app> -- /bin/bash

# Acceder al pod de utilidades
kubectl exec -it system-utils -- /bin/sh

# Ver logs de la aplicación
kubectl logs -f deployment/demo-app
```

### 7. Investigar Permisos y Seguridad

```powershell
# Ver ServiceAccounts
kubectl get serviceaccounts

# Ver Roles y ClusterRoles
kubectl get clusterroles | grep demo
kubectl describe clusterrole demo-cluster-role

# Ver qué puede hacer el ServiceAccount
kubectl auth can-i --list --as=system:serviceaccount:default:demo-service-account
```

## 🕵️ Actividades de Investigación

### Para Estudiantes:

1. **Analizar la configuración del deployment:**
   - ¿Qué puertos están expuestos?
   - ¿Qué usuario ejecuta el contenedor?
   - ¿Qué permisos tiene el ServiceAccount?

2. **Probar la aplicación web:**
   - ¿Qué sucede si ingresás comandos diferentes?
   - ¿Puedes leer archivos del sistema?
   - ¿Hay endpoints ocultos?

3. **Inspeccionar el pod de utilidades:**
   - ¿Por qué necesita tantos privilegios?
   - ¿Qué puede hacer desde ese pod?
   - ¿A qué tiene acceso?

4. **Revisar secretos y configuraciones:**
   - ¿Hay información sensible expuesta?
   - ¿Los secretos están bien protegidos?

## 🧹 Limpieza

Al finalizar la práctica:

**Windows:**
```powershell
.\cleanup.ps1
```

**Linux/Mac:**
```bash
./cleanup.sh
```

## ❓ Solución de Problemas

### Error de Permisos en Scripts
```powershell
# En Windows, ejecutar:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Error de Conexión a Kubernetes
```powershell
# Verificar contexto
kubectl config current-context

# Cambiar a contexto de Docker Desktop
kubectl config use-context docker-desktop
```

### Puertos en Uso
```powershell
# Cambiar puerto si 8080 está ocupado
kubectl port-forward service/demo-service 8081:80
```

---

¡Ahora puedes comenzar a explorar y aprender conceptos de Kubernetes de forma práctica!