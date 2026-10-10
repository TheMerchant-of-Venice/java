#!/bin/bash
set -euo pipefail

MAIN_CONFIG="/etc/ssh/sshd_config"
CLOUD_INIT_CONFIG="/etc/ssh/sshd_config.d/50-cloud-init.conf"

set_param() {
    local file="$1" key="$2" val="$3"

    if sudo grep -qE "^[[:space:]]*#?[[:space:]]*${key}[[:space:]]" "$file"; then
        sudo sed -i -E "s|^[[:space:]]*#?[[:space:]]*${key}[[:space:]]+.*|${key} ${val}|I" "$file"
    else
        echo "${key} ${val}" | sudo tee -a "$file" >/dev/null
    fi
}

#---------------------------------------------------------#
set_param "$MAIN_CONFIG" "PasswordAuthentication"       "no"
set_param "$MAIN_CONFIG" "KbdInteractiveAuthentication" "no"
set_param "$MAIN_CONFIG" "PermitRootLogin"              "no"
set_param "$MAIN_CONFIG" "PubkeyAuthentication"         "yes"

#----------------------------------------------------------#
if [ -f "$CLOUD_INIT_CONFIG" ]; then
    set_param "$CLOUD_INIT_CONFIG" "PasswordAuthentication"       "no"
    set_param "$CLOUD_INIT_CONFIG" "KbdInteractiveAuthentication" "no"
fi

#----------------------------------------------------------#
sudo sshd -t
sudo systemctl reload ssh 2>/dev/null || sudo systemctl reload sshd

