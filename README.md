# WireGuard

Docker-based WireGuard server using `lscr.io/linuxserver/wireguard:latest`.

## Quick Start

1. Create a runtime env file:

   ```sh
   cp .env.example .env
   ```

2. Edit `.env` and set at least:

   - `SERVERURL` to your public IP or domain name
   - `TZ` to your local timezone
   - `PEERS` to a number or comma-separated peer names

3. Start the service:

   ```sh
   ./run.sh
   ```

4. Watch the first startup logs to see generated peer QR codes:

   ```sh
   docker logs -f wireguard
   ```

5. Generated client configs will be stored under `./config/peer_*`.

## Host Requirements

- Forward UDP port `SERVERPORT` from your router to this host.
- Ensure the host kernel has the WireGuard module enabled.
- If the host firewall is enabled, allow UDP port `SERVERPORT`.

## Notes

- `ALLOWEDIPS=0.0.0.0/0` routes all client traffic through the tunnel.
- For split tunneling, set `ALLOWEDIPS` to only the networks that should use the VPN, for example `10.13.13.1/32,192.168.1.0/24`.
- To add more peers later, change `PEERS` and run `docker-compose up -d` again.
- To print QR codes again later, run `./show-peer.sh phone` or `./show-peer.sh 1`.
- To force config regeneration after changing server mode env values, remove `./config/wg_confs/wg0.conf` and restart the container.

## Client Mode

This setup is written for server mode. If you want client mode instead, remove the server-specific environment variables, place your client config under `./config/wg_confs/`, and restart the container.