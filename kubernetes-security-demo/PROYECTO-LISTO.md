# ✅ PROYECTO LISTO - Instrucciones de Inicio

## 🎯 Pasos para Iniciar (CORREGIDOS)

### 1. Abrir PowerShell como Administrador
```powershell
cd "C:\Users\StefanoIG\Desktop\Maholy\kubernetes-security-demo"
```

### 2. Si hay problemas de permisos:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### 3. Desplegar la aplicación:
```powershell
.\deploy-demo.ps1
```

### 4. Acceder a la aplicación:
```powershell
kubectl port-forward service/demo-service 8080:80
```

### 5. Abrir en el navegador:
**http://localhost:8080**

## 🔍 Para investigar las vulnerabilidades:

### Revisar permisos excesivos:
```powershell
kubectl describe clusterrole demo-cluster-role
kubectl auth can-i --list --as=system:serviceaccount:default:demo-service-account
```

### Acceder al pod privilegiado:
```powershell
kubectl exec -it system-utils -- /bin/sh
```

### Ver configuraciones sensibles:
```powershell
kubectl get configmap app-config -o yaml
kubectl get secret system-credentials -o yaml
```

### Probar endpoints ocultos:
```powershell
# Endpoint de mantenimiento
curl -H "X-Maintenance-Token: maintenance_token_123" http://localhost:8080/internal/maintenance

# Decodificar credenciales
echo "bWFpbnRlbmFuY2VfdG9rZW5fMTIz" | base64 -d
```

## 🧹 Limpiar al finalizar:
```powershell
.\cleanup.ps1
```

---

✅ **El proyecto está completamente funcional y listo para la clase!**

Los estudiantes tendrán que investigar y descubrir las vulnerabilidades por sí mismos.