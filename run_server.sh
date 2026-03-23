#!/bin/sh
set -eu

container_name="${CONTAINER_NAME:-wg-easy}"
state_dir="${WG_STATE_DIR:-$HOME/.wg-easy}"
docker_network="${DOCKER_NETWORK:-nginxNet}"
ui_insecure="${INSECURE:-true}"
disable_ipv6="${DISABLE_IPV6:-false}"
publish_udp="${PUBLISH_UDP:-false}"
publish_ui="${PUBLISH_UI:-false}"

legacy_password_hash="${PASSWORD_HASH:-}"
legacy_wg_host="${WG_HOST:-}"

init_enabled="${INIT_ENABLED:-}"
init_username="${INIT_USERNAME:-admin}"
init_password="${INIT_PASSWORD:-}"
init_host="${INIT_HOST:-${legacy_wg_host:-}}"
init_port="${INIT_PORT:-${WG_PORT:-51820}}"
ui_port="${WG_UI_PORT:-80}"
init_dns="${INIT_DNS:-${WG_DEFAULT_DNS:-}}"
init_allowed_ips="${INIT_ALLOWED_IPS:-${WG_ALLOWED_IPS:-}}"
init_ipv4_cidr="${INIT_IPV4_CIDR:-}"
init_ipv6_cidr="${INIT_IPV6_CIDR:-}"
route_enabled="${WG_EXTRA_ROUTE_ENABLED:-true}"
route_target="${WG_EXTRA_ROUTE_TARGET:-192.168.1.0/24}"
route_via="${WG_EXTRA_ROUTE_VIA:-10.0.8.202}"
route_dev="${WG_EXTRA_ROUTE_DEV:-wg0}"

port_args=""

if [ "$publish_udp" = "true" ]; then
  port_args="$port_args -p ${WG_PORT:-51820}:51820/udp"
fi

if [ "$publish_ui" = "true" ]; then
  port_args="$port_args -p $ui_port:80/tcp"
fi

mkdir -p "$state_dir"

if [ -n "$legacy_password_hash" ]; then
  echo "PASSWORD_HASH is only valid for wg-easy v14." >&2
  echo "Use INIT_PASSWORD for a fresh v15 setup, or migrate from a v14 backup in the Web UI." >&2
  exit 1
fi

if [ -z "$init_enabled" ]; then
  if [ -n "$init_password" ] && [ -n "$init_host" ]; then
    init_enabled=true
  else
    init_enabled=false
  fi
fi

docker rm -f "$container_name" >/dev/null 2>&1 || true

set -- \
  docker run -d \
  --name="$container_name" \
  --network="$docker_network" \
  -e INSECURE="$ui_insecure" \
  -e DISABLE_IPV6="$disable_ipv6" \
  -e INIT_ENABLED="$init_enabled" \
  -e PORT="80" \
  -e INIT_USERNAME="$init_username" \
  -e INIT_PASSWORD="$init_password" \
  -e INIT_HOST="$init_host" \
  -e INIT_PORT="$init_port" \
  -e INIT_DNS="$init_dns" \
  -e INIT_ALLOWED_IPS="$init_allowed_ips" \
  -e INIT_IPV4_CIDR="$init_ipv4_cidr" \
  -e INIT_IPV6_CIDR="$init_ipv6_cidr" \
  -v "$state_dir:/etc/wireguard" \
  -v /lib/modules:/lib/modules:ro \
  --cap-add=NET_ADMIN \
  --cap-add=SYS_MODULE \
  --sysctl="net.ipv4.conf.all.src_valid_mark=1" \
  --sysctl="net.ipv4.ip_forward=1" \
  --sysctl="net.ipv6.conf.all.disable_ipv6=0" \
  --sysctl="net.ipv6.conf.all.forwarding=1" \
  --sysctl="net.ipv6.conf.default.forwarding=1" \
  --restart unless-stopped

if [ "$publish_udp" = "true" ]; then
  set -- "$@" -p "${WG_PORT:-51820}:51820/udp"
fi

if [ "$publish_ui" = "true" ]; then
  set -- "$@" -p "$ui_port:80/tcp"
fi

set -- "$@" ghcr.io/wg-easy/wg-easy:15

"$@"

if [ "$route_enabled" = "true" ]; then
  attempt=0
  while ! docker exec "$container_name" ip link show dev "$route_dev" >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 15 ]; then
      echo "Timed out waiting for interface $route_dev in container $container_name." >&2
      exit 1
    fi
    sleep 1
  done

  docker exec "$container_name" \
    ip route replace "$route_target" via "$route_via" dev "$route_dev"
fi