#!/bin/bash
set -euo pipefail


bash update_release.sh
bash setup_ssh.sh
bash install_packages.sh
bash setup_postgresql.sh
bash setup_nginx.sh
bash build_app.sh
