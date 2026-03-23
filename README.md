# WireGuard Docker

这个分支只保留 `docker run` 方式。

## 文件说明

- `run.sh`: 统一入口，支持 `client` 和 `server`
- `run_client.sh`: 启动 linuxserver/wireguard 客户端容器
- `run_server.sh`: 启动 wg-easy 服务端容器
- `config/`: 客户端 WireGuard 配置与模板
- `wg0.local-gateway.conf.example`: 本地网关规则示例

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
./run_client.sh
```

可覆盖的环境变量：

- `CONTAINER_NAME`，默认 `wireguard`
- `PUID`，默认 `1000`
- `PGID`，默认 `1000`
- `TZ`，默认 `Asia/Shanghai`

## 服务端启动

直接执行：

```sh
./run.sh server
```

也可以直接执行：

```sh
./run_server.sh
```

服务端脚本现在固定使用 `ghcr.io/wg-easy/wg-easy:15`。

说明：

- `v15` 开始，`wg-easy` 的大部分详细配置都搬到了 Web 管理界面
- 不要使用无 tag 的 `latest`，官方文档说明它仍然指向 `v14`
- `v14` 的 `PASSWORD_HASH`、`WG_HOST` 这类环境变量不再是主要配置方式

默认行为：

- 默认通过 `INSECURE=true` 直接开放 HTTP Web UI，适合只在内网访问
- 如果没有传入 `INIT_PASSWORD`，首次启动会进入 `v15` 的 Web 安装向导
- 如果传入 `INIT_PASSWORD` 和 `INIT_HOST`，脚本会走 unattended setup，首次启动自动初始化
- 服务端容器启动后会在容器内执行一条静态路由，默认等价于 `ip route replace 192.168.1.0/24 via 10.0.8.202 dev wg0`

常用可覆盖变量：

- `WG_STATE_DIR`，默认 `$HOME/.wg-easy`
- `WG_PORT`，默认 `51820`
- `WG_UI_PORT`，默认 `80`
- `INSECURE`，默认 `true`
- `DISABLE_IPV6`，默认 `false`
- `INIT_USERNAME`，默认 `admin`
- `INIT_PASSWORD`，无默认值
- `INIT_HOST`，无默认值；如果还在用旧变量，也兼容读取 `WG_HOST`
- `INIT_PORT`，默认跟随 `WG_PORT`
- `INIT_DNS`，可兼容旧变量 `WG_DEFAULT_DNS`
- `INIT_ALLOWED_IPS`，可兼容旧变量 `WG_ALLOWED_IPS`
- `INIT_IPV4_CIDR` / `INIT_IPV6_CIDR`，按官方要求需要成对设置
- `WG_EXTRA_ROUTE_ENABLED`，默认 `true`
- `WG_EXTRA_ROUTE_TARGET`，默认 `192.168.1.0/24`
- `WG_EXTRA_ROUTE_VIA`，默认 `10.0.8.202`
- `WG_EXTRA_ROUTE_DEV`，默认 `wg0`

自动初始化示例：

```sh
export INIT_USERNAME=admin
export INIT_PASSWORD='change-this-password'
export INIT_HOST=wg.z-core.cn
export INIT_DNS='10.0.8.202'
export INIT_ALLOWED_IPS='10.0.8.0/24,192.168.1.0/24'
./run.sh server
```

如果你现在跑的是 `v14`，升级到 `v15` 前先在旧 Web UI 里导出 `wg0.json` 备份，再按 `v15` 的迁移向导导入。

## 停止命令

客户端：

```sh
docker rm -f wireguard
```

服务端：

```sh
docker rm -f wg-easy
```