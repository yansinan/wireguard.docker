#!/bin/sh
set -eu

mode="${1:-client}"

case "$mode" in
    client)
        compose_file="./docker-compose.yml"
        env_example="./.env.example"
        ;;
    server)
        compose_file="./docker-compose.server.yml"
        env_example="./.env.server.example"
        ;;
    *)
        echo "Usage: $0 [client|server]" >&2
        exit 1
        ;;
esac

if [ ! -f "./.env" ]; then
    echo "Missing .env. Copy ${env_example} to .env and edit it first." >&2
    exit 1
fi

mkdir -p ./config ./config/wg_confs

if [ "$mode" = "client" ]; then
    if [ -d "./config/wg_confs/wg_confs" ]; then
        echo "Invalid nested path detected: ./config/wg_confs/wg_confs/." >&2
        echo "Move *.conf files to ./config/wg_confs/ and remove the nested directory." >&2
        exit 1
    fi

    set -- ./config/wg_confs/*.conf
    if [ "$1" = "./config/wg_confs/*.conf" ]; then
        echo "Client mode requires tunnel config in ./config/wg_confs/, e.g. wg0.conf." >&2
        exit 1
    fi
fi

docker-compose -f "$compose_file" up -d