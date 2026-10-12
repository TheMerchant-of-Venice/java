#!/bin/bash
set -euo pipefail

CONFIG_DIR="/home/flex/java_project/configs"

NGINX_CONF_SRC="$CONFIG_DIR/nginx.conf"
NGINX_SITE_SRC="$CONFIG_DIR/default"

NGINX_CONF_DST="/etc/nginx/nginx.conf"
NGINX_SITE_DST="/etc/nginx/sites-available/default"

sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/nginx-selfsigned.key \
    -out /etc/ssl/certs/nginx-selfsigned.crt \
    -subj "/C=BY/ST=Minsk/L=Minsk/O=Dev/CN=webserver/"

sudo cp "$NGINX_CONF_SRC" "$NGINX_CONF_DST"
sudo cp "$NGINX_SITE_SRC" "$NGINX_SITE_DST"

if sudo nginx -t; then
    sudo systemctl reload nginx
else
    echo "Ошибка в конфигурации nginx." >&2
    exit 1
fi
