#!/usr/bin/env bash

if [ -z "$HCLOUD_TOKEN" ]; then
    echo "BLAD: Brak zmiennej srodowiskowej HCLOUD_TOKEN."
    echo "Uzycie: export HCLOUD_TOKEN="..." && chmod +x deploy.sh && ./deploy.sh"
    exit 1
fi

echo "Inicializacja terraform"
terraform init

echo "Wdrozenie infrastruktury"
terraform apply -var="hcloud_token=$HCLOUD_TOKEN" -auto-approve

echo "GOTOWE!"
