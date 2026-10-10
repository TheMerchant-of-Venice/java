#!/bin/bash
set -euo pipefail

# --- Пути ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
CONFIG_DIR="$ROOT_DIR/configs"

APP_DIR="$ROOT_DIR/Java-app"
FRONT_DIR="$APP_DIR/front-end"
BACK_DIR="$APP_DIR/back-end"
WEB_ROOT="/var/www/build"

UNIT_SRC="$CONFIG_DIR/java-app.service"
UNIT_DST="/etc/systemd/system/java-app.service"

# --- Проверки ---
[ -d "$FRONT_DIR" ] || { echo "❌ Нет $FRONT_DIR" >&2; exit 1; }
[ -d "$BACK_DIR" ]  || { echo "❌ Нет $BACK_DIR" >&2; exit 1; }
[ -f "$UNIT_SRC" ]  || { echo "❌ Нет $UNIT_SRC" >&2; exit 1; }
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
echo "▶ Устанавливаю $UNIT_SRC → $UNIT_DST"
sudo cp "$UNIT_SRC" "$UNIT_DST"
sudo chmod 0644 "$UNIT_DST"

# ----------------- Перезапуск -----------------
echo "▶ daemon-reload..."
sudo systemctl daemon-reload

echo "▶ Перезапускаю java-app..."
sudo systemctl reset-failed java-app 2>/dev/null || true
sudo systemctl restart java-app

echo "▶ Статус:"
sudo systemctl --no-pager --lines=0 status java-app || true

echo "✅ Готово"
