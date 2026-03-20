# WireGuard Docker

这个模块用于在 Docker 中运行 WireGuard，默认按客户端模式启动，也保留服务端模式。

## 你要的拓扑

- 云端 Docker: WireGuard 服务端
- 本地 Docker: WireGuard 客户端（作为本地局域网网关）
- 目标: WireGuard 中任意节点都可以访问 `192.168.1.0/24`

## 文件说明

- `docker-compose.yml`: 客户端模式配置（默认）
- `docker-compose.server.yml`: 服务端模式配置
- `.env.example`: 客户端环境变量模板
- `.env.server.example`: 服务端环境变量模板
- `wg0.local-gateway.conf.example`: 本地网关客户端配置模板
- `run.sh`: 统一启动脚本，支持 `client` 和 `server`
- `show-peer.sh`: 服务端查看 peer 二维码

## 方案步骤

### 1. 云端启动 WireGuard 服务端

```sh
cp .env.server.example .env
```

按需修改 `.env`，至少关注：

- `SERVERURL`: 云服务器公网 IP 或域名
- `SERVERPORT`: 对外 UDP 端口
- `PEERS`: 建议包含一个本地网关 peer，例如 `phone,laptop,localgw`
- `ALLOWEDIPS`: 建议设置为 `10.13.13.0/24,192.168.1.0/24`
- `SERVER_ALLOWEDIPS_PEER_localgw=192.168.1.0/24`

启动：

```sh
./run.sh server
docker logs -f wireguard
```

服务端会生成 `peer_localgw.conf`，它就是本地 Docker 客户端要使用的基础配置。

### 2. 本地启动 WireGuard 客户端网关

```sh
cp .env.example .env
mkdir -p ./config/wg_confs
cp /path/to/peer_localgw.conf ./config/wg_confs/wg0.conf
```

然后在 `wg0.conf` 里加入本地网关转发规则（见 `wg0.local-gateway.conf.example` 的 `PostUp/PreDown`）。

启动：

```sh
./run.sh client
docker logs -f wireguard
```

说明：

- `run.sh` 在客户端模式会检查 `./config/wg_confs/*.conf`。
- `./config/wg_confs/wg_confs/` 是错误目录结构，脚本会直接报错并要求你手动修正。

### 3. 访问本地局域网 `192.168.1.x`

默认按模板使用 NAT（MASQUERADE）时，不需要改家庭路由器静态路由，最容易成功。

如果你希望保留源地址（不做 NAT），则需要在家庭路由器上加静态路由：

- 目标网段：`10.13.13.0/24`
- 下一跳：本地 Docker 主机的局域网 IP（例如 `192.168.1.10`）

## 常见排查

- 云服务器安全组/防火墙需放行 UDP `SERVERPORT`。
- 本地 LAN 设备防火墙要允许来自网关主机的访问。
- 若客户端日志出现 IPv6 相关异常，可把客户端配置里的 `AllowedIPs` 中 `::/0` 去掉。

## 停止命令

客户端：

```sh
docker-compose -f docker-compose.yml down
```

服务端：

```sh
docker-compose -f docker-compose.server.yml down
```