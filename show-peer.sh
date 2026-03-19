#!/bin/sh
set -eu

if [ "$#" -eq 0 ]; then
    echo "Usage: $0 <peer-name-or-number> [more peers...]" >&2
    exit 1
fi

docker exec -it wireguard /app/show-peer "$@"