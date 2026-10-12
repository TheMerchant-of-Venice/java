#!/bin/bash
set -euo pipefail

GRADLE_VERSION="8.10.1"
GRADLE_DIR="/opt/gradle/gradle-${GRADLE_VERSION}"
NODE_VERSION="22"


sudo apt install -y \
    postgresql \
    postgresql-contrib \
    nginx \
    openjdk-21-jdk \
    unzip \
    redis-server \
    curl \
    wget \
    ca-certificates \
    gnupg

#------------------node install----------------------------------#

curl -fsSL "https://deb.nodesource.com/setup_${NODE_VERSION}.x" | sudo -E bash
sudo apt install -y nodejs

#------------------gradele install--------------------------------#

wget -q -O /tmp/gradle.zip \
    "https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip"

sudo unzip -o -d /opt/gradle /tmp/gradle.zip

export PATH="${GRADLE_DIR}/bin:$PATH"

