#!/bin/bash
set -euo pipefail

sudo tee /etc/ssh/sshd_config.d/50-cloud-init.conf <<'EOF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
PubkeyAuthentication yes
EOF

sudo systemctl reload sshd
