#!/bin/bash

sudo apt update
sudo apt full-upgrade -y
sudo apt autoremove --purge



if ! do-release-upgrade -f DistUpgradeViewNonInteractive; then
    return_code=$?
    if [ "$return_code" -eq 1 ]; then
        echo "Нет доступного релиза"
    else
        echo "Код возврата $return_code" >&2
        exit "$return_code"
    fi
fi
