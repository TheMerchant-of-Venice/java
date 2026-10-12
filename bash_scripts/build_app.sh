#!/bin/bash
set -euo pipefail

SCRIPT_DIR="/home/flex/java_project/bash_scripts"
CONFIG_DIR="/home/flex/java_project/configs"

APP_DIR="/home/flex/java_project/Java-app"
FRONT_DIR="/home/flex/java_project/Java-app/front-end"
BACK_DIR="/home/flex/java_project/Java-app/back-end"
WEB_ROOT="/var/www/build"

UNIT_SRC="$CONFIG_DIR/java-app.service"
UNIT_DST="/etc/systemd/system/java-app.service"


# ----------------- Frontend -----------------
cd "$FRONT_DIR"

if [ -f package-lock.json ]; then
    echo "  → npm ci"
    npm ci
else
    echo "  → npm install (lockfile отсутствует)"
    npm install
fi

npm run build

BUILD_OUT="$FRONT_DIR/build"
[ -d "$BUILD_OUT" ] || { echo "Нет $BUILD_OUT после сборки" >&2; exit 1; }

sudo mkdir -p "$WEB_ROOT"
sudo find "$WEB_ROOT" -mindepth 1 -delete
sudo cp -a "$BUILD_OUT/." "$WEB_ROOT/"
sudo find "$WEB_ROOT" -type d -exec chmod 755 {} \;
sudo find "$WEB_ROOT" -type f -exec chmod 644 {} \;
sudo chown -R www-data:www-data "$WEB_ROOT"

# ----------------- Backend -----------------
cd "$BACK_DIR"

WRAPPER_PROPS="gradle/wrapper/gradle-wrapper.properties"
NEEDED_VERSION=""
if [ -f "$WRAPPER_PROPS" ]; then
    NEEDED_VERSION=$(grep -oP 'gradle-\K[0-9.]+(?=-bin)' "$WRAPPER_PROPS" 2>/dev/null || true)
fi

SYSTEM_GRADLE="/opt/gradle/gradle-${NEEDED_VERSION}/bin/gradle"
if [ -n "$NEEDED_VERSION" ] && [ -x "$SYSTEM_GRADLE" ]; then
    echo "  → системный Gradle $NEEDED_VERSION"
    export PATH="/opt/gradle/gradle-${NEEDED_VERSION}/bin:$PATH"
    gradle bootJar
elif [ -x ./gradlew ]; then
    echo "  → wrapper ./gradlew"
    ./gradlew bootJar
else
    echo "  → gradle из PATH"
    gradle bootJar
fi

JAR=$(ls "$BACK_DIR"/build/libs/*.jar | grep -v plain | head -n1)
[ -n "$JAR" ] || { echo "jar не найден"; exit 1; }

# ----------------- systemd unit -----------------
sudo cp "$UNIT_SRC" "$UNIT_DST"
sudo chmod 0644 "$UNIT_DST"

# ----------------- Перезапуск -----------------
sudo systemctl daemon-reload
sudo systemctl restart java-app
