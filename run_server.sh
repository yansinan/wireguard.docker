#!/bin/sh
set -eu

container_name="${CONTAINER_NAME:-wg-easy}"
wg_host="${WG_HOST:?Set WG_HOST before running this script.}"
password_hash="${PASSWORD_HASH:?Set PASSWORD_HASH before running this script.}"
state_dir="${WG_STATE_DIR:-$HOME/.wg-easy}"

mkdir -p "$state_dir"
docker rm -f "$container_name" >/dev/null 2>&1 || true

docker run -d \
  --name="$container_name" \
  -e WG_HOST="$wg_host" \
  -e PASSWORD_HASH="$password_hash" \
  -e WG_DEFAULT_ADDRESS="${WG_DEFAULT_ADDRESS:-10.0.8.x}" \
  -e WG_DEFAULT_DNS="${WG_DEFAULT_DNS:-10.0.8.202}" \
  -e WG_ALLOWED_IPS="${WG_ALLOWED_IPS:-10.0.8.0/24,192.168.1.0/24}" \
  -v "$state_dir:/etc/wireguard" \
  -p "${WG_PORT:-51820}:51820/udp" \
  -p "${WG_UI_PORT:-51821}:51821/tcp" \
  --cap-add=NET_ADMIN \
  --cap-add=SYS_MODULE \
  --sysctl="net.ipv4.conf.all.src_valid_mark=1" \
  --sysctl="net.ipv4.ip_forward=1" \
  --restart unless-stopped \
  ghcr.io/wg-easy/wg-easy