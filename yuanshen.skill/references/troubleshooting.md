# 常见故障

## apt Hash Sum mismatch

通常是镜像同步中或缓存损坏。处理顺序：

```bash
sudo rm -rf /var/lib/apt/lists/*
sudo apt-get clean
sudo apt-get update
```

如果仍失败，换另一个镜像，不要反复重试同一个正在同步的源。

## apt NO_PUBKEY

不要盲目 `apt-key adv`。先确认是第三方源还是官方源。Ubuntu/Debian 官方源通常应该由系统 keyring 提供；第三方源应使用 `Signed-By`。

## pip 仍然访问 pypi.org

检查优先级：

```bash
python -m pip config debug
python -m pip config list
env | grep -E 'PIP_|UV_'
```

项目级 `pip.conf`、环境变量、工具参数可能覆盖用户级配置。

## npm 仍然访问 registry.npmjs.org

检查 `.npmrc` 层级：

```bash
npm config list -l | grep registry
find . -name .npmrc -maxdepth 3 -print
```

私有 scope 可能有独立 registry，不要覆盖企业私有源。

## Docker mirror 不生效

检查：

```bash
docker info | grep -A10 'Registry Mirrors'
sudo systemctl status docker --no-pager
sudo journalctl -u docker -n 80 --no-pager
```

Docker Hub 镜像服务经常变化；如果 mirror 返回 403/404，换候选源或使用云厂商内网镜像。

