#!/bin/bash
set -euo pipefail

SOURCE_HOST="192.168.118.150"
SOURCE_USER="flex"
SOURCE_DIR="/home/flex/nginx_configs"
SSH="${SOURCE_USER}@${SOURCE_HOST}"

#-----------------------------------------------#

sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/nginx-selfsigned.key \
    -out /etc/ssl/certs/nginx-selfsigned.crt \
    -subj "/C=BY/ST=Minsk/L=Minsk/O=Dev/CN=webserver/"

#----------------------------------------------#

ssh "$SSH" "cat ${SOURCE_DIR}/nginx.conf" | sudo tee /etc/nginx/nginx.conf >/dev/null
ssh "$SSH" "cat ${SOURCE_DIR}/default"    | sudo tee /etc/nginx/sites-available/default >/dev/null


#------------------------------------------------#
if sudo nginx -t; then
    sudo systemctl reload nginx
else
    echo "Ошибка в конфигурации nginx">&2
    exit 1
fi
