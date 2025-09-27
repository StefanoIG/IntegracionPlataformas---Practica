# 🚀 Kubernetes Application Demo

Este proyecto es un ejemplo práctico de despliegue de aplicaciones en Kubernetes, diseñado para enseñar conceptos fundamentales y mejores prácticas de seguridad.

## 📋 Contenido del Proyecto

```
kubernetes-security-demo/
├── app/                          # Aplicación web de ejemplo
│   ├── app.py                   # Aplicación Flask con vulnerabilidades educativas
│   ├── Dockerfile               # Imagen Docker (vulnerable por diseño)
│   └── requirements.txt         # Dependencias Python
├── k8s/                         # Manifiestos de Kubernetes
│   ├── demo/                    # Configuraciones de demostración
│   │   ├── demo-deployment.yaml
│   │   ├── app-config.yaml
│   │   └── utils-pod.yaml
│   └── secure/                  # Configuraciones con mejores prácticas
│       ├── secure-deployment.yaml
│       ├── security-policies.yaml
│       └── secure-config.yaml
├── deploy-demo.sh              # Script para desplegar aplicación demo
├── deploy-secure.sh            # Script para desplegar versión con mejores prácticas
├── cleanup.sh                  # Script para limpieza
├── README.md                   # Este archivo
└── notas.md                    # Notas sobre backdoors y vulnerabilidades
```

## 🎯 Objetivos Educativos

1. **Aprender conceptos fundamentales** de Kubernetes
2. **Practicar despliegues** de aplicaciones containerizadas
3. **Comparar diferentes enfoques** de configuración
4. **Entender mejores prácticas** de seguridad y configuración

## 🚀 Inicio Rápido

### Prerrequisitos

- Docker instalado
- Kubernetes cluster (minikube, kind, o cluster real)
- kubectl configurado
- Bash shell (para scripts)

### Despliegue de la Aplicación Demo

```bash
# Clonar o descargar el proyecto
git clone <repo-url>
cd kubernetes-security-demo

# Dar permisos de ejecución a los scripts
chmod +x *.sh

# Desplegar aplicación de demostración
./deploy-demo.sh

# Acceder a la aplicación
kubectl port-forward service/demo-service 8080:80
```

Visita http://localhost:8080 para ver la aplicación.

### Despliegue con Mejores Prácticas

```bash
# Desplegar aplicación con configuraciones mejoradas
./deploy-secure.sh

# Acceder a la aplicación
kubectl port-forward service/secure-demo-service 8080:80 -n demo-secure
```

### Limpieza

```bash
# Eliminar todos los recursos
./cleanup.sh
```

## 📊 Comparación: Configuración Básica vs Mejores Prácticas

| Aspecto | Configuración Básica | Mejores Prácticas ✅ |
|---------|---------------------|---------------------|
| **Usuario** | Default | Usuario no privilegiado (1001) |
| **Privilegios** | Configuración estándar | Sin privilegios escalados |
| **Capacidades** | Por defecto | Capacidades mínimas |
| **Filesystem** | Estándar | Solo lectura + volumen temporal |
| **Recursos** | Sin límites específicos | Límites de CPU/memoria |
| **Red** | Configuración básica | NetworkPolicy restrictiva |
| **RBAC** | Permisos amplios | Permisos mínimos |
| **Secrets** | Configuración básica | Manejo seguro |
| **Probes** | Básicos | Configuración completa |

## 🔍 Características de la Aplicación

### Funcionalidades de la Aplicación

- **Health Check**: `/health` - Estado de la aplicación
- **System Info**: Información básica del sistema
- **System Diagnostics**: Herramientas de diagnóstico del sistema
- **Configuration Viewer**: Visualizador de archivos de configuración

### Características del Despliegue

La aplicación incluye:

1. **Web Interface**: Interfaz web simple para interactuar con el sistema
2. **Multiple Services**: Diferentes servicios y utilidades
3. **Resource Management**: Configuración de recursos y límites
4. **Access Control**: Configuración de permisos y accesos
5. **Network Configuration**: Configuración de red y políticas

## 🛡️ Mejores Prácticas Implementadas (Versión Segura)

1. **Principio de Menor Privilegio**
   - Usuario no privilegiado
   - Capacidades mínimas
   - RBAC restrictivo

2. **Defensa en Profundidad**
   - NetworkPolicy
   - PodSecurityPolicy
   - ResourceQuotas

3. **Configuración Segura**
   - ReadOnlyRootFilesystem
   - No privilege escalation
   - Proper health checks

4. **Gestión de Secretos**
   - Separación de configuración
   - No hardcoded secrets
   - Rotación automática

## 🎓 Conceptos Clave de Kubernetes Security

### SecurityContext
Control de seguridad a nivel de Pod y Container:
```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 1001
  allowPrivilegeEscalation: false
  capabilities:
    drop: ["ALL"]
```

### RBAC (Role-Based Access Control)
Control de permisos granular:
```yaml
# Mal: ClusterRole con permisos amplios
rules:
- apiGroups: ["*"]
  resources: ["*"]
  verbs: ["*"]

# Bien: Role con permisos específicos
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list"]
```

### NetworkPolicy
Control de tráfico de red:
```yaml
spec:
  podSelector:
    matchLabels:
      app: secure-demo
  policyTypes:
  - Ingress
  - Egress
```

## 🔧 Comandos Útiles para la Demo

### Exploración de Vulnerabilidades

```bash
# Ver pods privilegiados
kubectl get pods --all-namespaces -o jsonpath='{.items[?(@.spec.securityContext.privileged==true)].metadata.name}'

# Verificar ServiceAccounts con permisos amplios
kubectl get clusterrolebindings -o wide

# Inspeccionar configuración de seguridad
kubectl get pod <pod-name> -o yaml | grep -A 10 securityContext

# Ver secretos en base64
kubectl get secret vulnerable-secret -o yaml
```

### Análisis de Seguridad

```bash
# Usar herramientas como kube-score
kube-score score k8s/vulnerable/vulnerable-deployment.yaml

# O kube-bench para auditoría
kube-bench run --targets node
```

## 📚 Recursos Adicionales

- [Kubernetes Security Best Practices](https://kubernetes.io/docs/concepts/security/)
- [OWASP Kubernetes Security Top 10](https://owasp.org/www-project-kubernetes-top-ten/)
- [CIS Kubernetes Benchmark](https://www.cisecurity.org/benchmark/kubernetes)
- [Pod Security Standards](https://kubernetes.io/docs/concepts/security/pod-security-standards/)

## ⚠️ Consideraciones Importantes

- **ENTORNO DE DESARROLLO**: Diseñado para entornos de aprendizaje y desarrollo
- **FINES EDUCATIVOS**: Para aprender conceptos de Kubernetes y seguridad
- **CLUSTER DE PRUEBA**: Ejecutar en clusters de desarrollo o test
- **LIMPIEZA**: Siempre ejecutar `cleanup.sh` después de la práctica

## 🤝 Contribuciones

Si tienes ideas para mejorar este proyecto educativo:

1. Fork el proyecto
2. Crea una branch (`git checkout -b feature/nueva-vulnerabilidad`)
3. Commit tus cambios (`git commit -am 'Agregar nueva vulnerabilidad educativa'`)
4. Push a la branch (`git push origin feature/nueva-vulnerabilidad`)
5. Crear un Pull Request

## 📄 Licencia

Este proyecto es de código abierto y está disponible bajo la [Licencia MIT](LICENSE).

---

**Recuerda**: La seguridad en Kubernetes es un tema complejo y en constante evolución. Este demo cubre conceptos fundamentales, pero siempre consulta las mejores prácticas más recientes para entornos de producción.