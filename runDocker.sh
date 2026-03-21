#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$script_dir"

container_name="${CONTAINER_NAME:-wireguard}"
config_dir="$script_dir/config"
wg_conf_dir="$config_dir/wg_confs"

mkdir -p "$config_dir" "$wg_conf_dir"

if [ -d "$wg_conf_dir/wg_confs" ]; then
  echo "Invalid nested path detected: $wg_conf_dir/wg_confs/." >&2
  echo "Move *.conf files to $wg_conf_dir/ and remove the nested directory." >&2
  exit 1
fi

set -- "$wg_conf_dir"/*.conf
if [ "$1" = "$wg_conf_dir/*.conf" ]; then
  echo "Client mode requires tunnel config in $wg_conf_dir/, e.g. wg0.conf." >&2
  exit 1
fi

docker rm -f "$container_name" >/dev/null 2>&1 || true
docker run -d \
  --name="$container_name" \
  --network=host \
  --cap-add=NET_ADMIN \
  --cap-add=SYS_MODULE \
  --sysctl="net.ipv4.conf.all.src_valid_mark=1" \
  --sysctl="net.ipv4.ip_forward=1" \
  -e PUID="${PUID:-1000}" \
  -e PGID="${PGID:-1000}" \
  -e TZ="${TZ:-Asia/Shanghai}" \
  -v "$config_dir:/config" \
  -v /lib/modules:/lib/modules:ro \
  --restart unless-stopped \
  lscr.io/linuxserver/wireguard:latest
