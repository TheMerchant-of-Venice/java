#!/bin/bash
set -euo pipefail

GRADLE_VERSION="8.10.1"
NODE_VERSION="22"

#-----------------------------------------#
export DEBIAN_FRONTEND=noninteractive
export NEEDRESTART_MODE=a

packages=(
    postgresql
    postgresql-contrib
    nginx
    openjdk-21-jdk
    unzip
    redis-server
    curl
    wget
    ca-certificates
    gnupg
)
sudo -E apt-get install -y "${packages[@]}"

#----------------------------------------------------------#
curl -fsSL "https://deb.nodesource.com/setup_${NODE_VERSION}.x" -o /tmp/nodesource.sh
sudo -E bash /tmp/nodesource.sh
rm -f /tmp/nodesource.sh
sudo -E apt-get install -y nodejs



#----------------------------------------------------------#
GRADLE_DIR="/opt/gradle/gradle-${GRADLE_VERSION}"

cd /tmp
wget -q -O "gradle-${GRADLE_VERSION}-bin.zip" \
   "https://services.gradle.org/distributions/gradle-${GRADLE_VERSION}-bin.zip"
sudo unzip -o -d /opt/gradle "gradle-${GRADLE_VERSION}-bin.zip"

#-----------------------------------------------------------#
echo "export PATH=${GRADLE_DIR}/bin:\$PATH" | \
    sudo tee /etc/profile.d/gradle.sh
sudo chmod +x /etc/profile.d/gradle.sh
export PATH="${GRADLE_DIR}/bin:$PATH"

