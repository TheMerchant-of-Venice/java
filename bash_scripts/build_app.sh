#!/bin/bash
set -euo pipefail

# --- Пути локальные ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)/Java-app"
FRONT_DIR="$APP_DIR/front-end"
BACK_DIR="$APP_DIR/back-end"
WEB_ROOT="/var/www/build"

# --- Источник unit-файлов ---
SOURCE_HOST="192.168.118.150"
SOURCE_USER="flex"
SOURCE_DIR="/home/flex/systemd_configs"
SSH_CMD="ssh -o BatchMode=yes -o ConnectTimeout=5 ${SOURCE_USER}@${SOURCE_HOST}"

# --- Проверки ---
[ -d "$FRONT_DIR" ] || { echo "❌ Нет $FRONT_DIR" >&2; exit 1; }
[ -d "$BACK_DIR" ]  || { echo "❌ Нет $BACK_DIR" >&2; exit 1; }
command -v npm >/dev/null 2>&1 || { echo "❌ npm не найден" >&2; exit 1; }

# ----------------- Frontend -----------------
echo "▶ Сборка frontend..."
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
[ -d "$BUILD_OUT" ] || { echo "❌ Нет $BUILD_OUT после сборки" >&2; exit 1; }

echo "▶ Копирую $BUILD_OUT → $WEB_ROOT"
sudo mkdir -p "$WEB_ROOT"
sudo find "$WEB_ROOT" -mindepth 1 -delete
sudo cp -a "$BUILD_OUT/." "$WEB_ROOT/"
sudo find "$WEB_ROOT" -type d -exec chmod 755 {} \;
sudo find "$WEB_ROOT" -type f -exec chmod 644 {} \;
sudo chown -R www-data:www-data "$WEB_ROOT"
echo "  ✓ файлов: $(find "$WEB_ROOT" -type f | wc -l)"

# ----------------- Backend -----------------
echo "▶ Сборка backend..."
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
[ -n "$JAR" ] || { echo "❌ jar не найден" >&2; exit 1; }
echo "  ✓ собрано: $JAR"

# ----------------- systemd unit -----------------
echo "▶ Копирую unit-файлы с ${SOURCE_USER}@${SOURCE_HOST}:${SOURCE_DIR}"

# Проверка доступности источника
$SSH_CMD "test -d '${SOURCE_DIR}'" \
    || { echo "❌ Нет ${SOURCE_DIR} на ${SOURCE_HOST}" >&2; exit 1; }

for unit in $($SSH_CMD "ls '${SOURCE_DIR}'/*.service 2>/dev/null"); do
    name="$(basename "$unit")"
    echo "  → ${name}"
    $SSH_CMD "cat '${unit}'" | sudo tee "/etc/systemd/system/${name}" >/dev/null
    sudo chmod 0644 "/etc/systemd/system/${name}"
done

# ----------------- Перезапуск -----------------
echo "▶ daemon-reload..."
sudo systemctl daemon-reload

echo "▶ Перезапускаю java-app..."
sudo systemctl reset-failed java-app 2>/dev/null || true
sudo systemctl restart java-app

echo "▶ Статус:"
sudo systemctl --no-pager --lines=0 status java-app || true

echo "✅ Готово"
