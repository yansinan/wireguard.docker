#!/bin/sh
set -eu

if [ ! -f ./.env ]; then
    echo "Missing .env. Copy .env.example to .env and edit it first." >&2
    exit 1
fi

mkdir -p ./config
docker-compose up -d