#!/bin/sh
set -eu

mode="${1:-client}"

case "$mode" in
    client)
        exec "$(dirname "$0")/run_client.sh"
        ;;
    server)
        exec "$(dirname "$0")/run_server.sh"
        ;;
    *)
        echo "Usage: $0 [client|server]" >&2
        exit 1
        ;;
esac