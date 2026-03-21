# WireGuard Docker

这个分支只保留 `docker run` 方式。

## 文件说明

- `run.sh`: 统一入口，支持 `client` 和 `server`
- `runDocker.sh`: 启动 linuxserver/wireguard 客户端容器
- `runWG-easy-server.sh`: 启动 wg-easy 服务端容器
- `config/`: 客户端 WireGuard 配置与模板
- `wg0.local-gateway.conf.example`: 本地网关规则示例
- `show-peer.sh`: 查看 linuxserver/wireguard 容器里的 peer 信息

## 分支约定

- `docker_run`: 只保留 `docker run` 脚本
- `docker-compse`: 保留 `docker-compose` 方案
- `config/`: 两个分支都保留这套目录结构，后续配置继续共用

## 客户端启动

把客户端配置放到 `./config/wg_confs/wg0.conf`，然后执行：

```sh
./run.sh client
```

也可以直接执行：

```sh
./runDocker.sh
```

可覆盖的环境变量：

- `CONTAINER_NAME`，默认 `wireguard`
- `PUID`，默认 `1000`
- `PGID`，默认 `1000`
- `TZ`，默认 `Asia/Shanghai`

## 服务端启动

先准备环境变量：

```sh
export WG_HOST=39.98.68.14
export PASSWORD_HASH='your-bcrypt-hash'
```

然后执行：

```sh
./run.sh server
```

也可以直接执行：

```sh
./runWG-easy-server.sh
```

常用可覆盖变量：

- `WG_DEFAULT_ADDRESS`，默认 `10.0.8.x`
- `WG_DEFAULT_DNS`，默认 `10.0.8.1`
- `WG_ALLOWED_IPS`，默认 `10.0.8.0/24,192.168.1.0/24`
- `WG_STATE_DIR`，默认 `$HOME/.wg-easy`
- `WG_PORT`，默认 `51820`
- `WG_UI_PORT`，默认 `51821`

## 停止命令

客户端：

```sh
docker rm -f wireguard
```

服务端：

```sh
docker rm -f wg-easy
```