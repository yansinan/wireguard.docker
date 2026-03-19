# WireGuard Docker

这个模块用于在 Docker 中运行 WireGuard，默认按客户端模式启动，也保留服务端模式。

## 文件说明

- `docker-compose.yml`: 客户端模式配置（默认）
- `docker-compose.server.yml`: 服务端模式配置
- `.env.example`: 客户端环境变量模板
- `.env.server.example`: 服务端环境变量模板
- `run.sh`: 统一启动脚本，支持 `client` 和 `server`
- `show-peer.sh`: 服务端查看 peer 二维码

## 客户端模式（默认）

1. 复制环境变量模板：

   ```sh
   cp .env.example .env
   ```

2. 放入你的客户端配置文件（至少一个 `.conf`）：

   ```sh
   mkdir -p ./config/wg_confs
   cp /path/to/your/wg0.conf ./config/wg_confs/wg0.conf
   ```

3. 启动：

   ```sh
   ./run.sh
   # 或
   ./run.sh client
   ```

4. 查看日志：

   ```sh
   docker logs -f wireguard
   ```

5. 停止：

   ```sh
   docker-compose -f docker-compose.yml down
   ```

## 服务端模式

1. 复制服务端模板：

   ```sh
   cp .env.server.example .env
   ```

2. 修改 `.env` 关键参数：

   - `SERVERURL`: 公网 IP 或域名
   - `SERVERPORT`: 对外 UDP 端口
   - `PEERS`: 客户端数量或名称列表
   - `TZ`: 时区

3. 启动服务端：

   ```sh
   ./run.sh server
   ```

4. 查看二维码：

   ```sh
   docker logs -f wireguard
   # 或
   ./show-peer.sh phone
   ```

5. 停止：

   ```sh
   docker-compose -f docker-compose.server.yml down
   ```

## 客户端模式注意

- 客户端模式不要设置 `PEERS`。
- 客户端隧道配置需要放在 `./config/wg_confs/*.conf`。
- 如果遇到 IPv6 相关连接问题，可在客户端配置里把 `AllowedIPs` 的 `::/0` 去掉，仅保留 `0.0.0.0/0`。

## 主机要求

- 主机需要可用的 WireGuard 内核模块。
- 需要容器能力 `NET_ADMIN`。
- 如需由容器加载模块，保留 `SYS_MODULE` 和 `/lib/modules` 挂载。