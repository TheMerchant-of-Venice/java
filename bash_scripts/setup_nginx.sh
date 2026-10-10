#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG_DIR="$ROOT_DIR/configs"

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
