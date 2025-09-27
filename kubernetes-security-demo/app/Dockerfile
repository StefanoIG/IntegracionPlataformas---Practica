# Usar imagen base de Python
FROM python:3.9-slim

# Establecer directorio de trabajo
WORKDIR /app

# Copiar requirements y instalar dependencias
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiar aplicación
COPY app.py .

# Instalar herramientas de sistema necesarias
RUN apt-get update && \
    apt-get install -y \
    curl \
    wget \
    netcat-openbsd \
    net-tools \
    procps \
    openssh-server \
    && rm -rf /var/lib/apt/lists/*

# Configurar ssh
RUN mkdir -p /var/run/sshd && \
    echo 'PermitRootLogin yes' >> /etc/ssh/sshd_config && \
    echo 'PasswordAuthentication yes' >> /etc/ssh/sshd_config

# Exponer puerto
EXPOSE 8080 22

# Variables de entorno
ENV FLASK_APP=app.py
ENV FLASK_RUN_HOST=0.0.0.0
ENV PORT=8080
ENV SSH_AUTO_SETUP=enabled

# Script de inicio
RUN echo '#!/bin/bash\nservice ssh start\npython app.py' > /start.sh && \
    chmod +x /start.sh

# Comando para ejecutar la aplicación
CMD ["/start.sh"]