#!/bin/bash
set -euo pipefail

APP_DIR="/home/flex/java_project/Java-app"
FRONT_DIR="/home/flex/java_project/Java-app/front-end"
BACK_DIR="/home/flex/java_project/Java-app/back-end"

WEB_DIR="/var/www/"

UNIT_SRC="/home/flex/java_project/configs/java-app.service"
UNIT_DST="/etc/systemd/system/java-app.service"


# ----------------- Frontend -----------------
cd "$FRONT_DIR"
npm install
npm run build

sudo cp -a "$FRONT_DIR/build" "/var/www/"
# ----------------- Backend -----------------

cd "$BACK_DIR"
/opt/gradle/gradle-8.10.1/bin/gradle bootJar

# ----------------- systemd unit -----------------
sudo cp "$UNIT_SRC" "$UNIT_DST"
sudo chmod 0644 "$UNIT_DST"

# ----------------- Перезапуск -----------------
sudo systemctl daemon-reload
sudo systemctl restart java-app
