#!/bin/bash
set -euo pipefail


#bash update_release.sh
bash ssh.sh
bash install_packages.sh
bash postgresql.sh
bash nginx.sh
bash build_app.sh
bash ufw.sh
