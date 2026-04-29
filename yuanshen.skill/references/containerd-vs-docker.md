# Docker 与 containerd 镜像配置差异

Docker Engine:

- Main file: `/etc/docker/daemon.json`
- Key: `registry-mirrors`
- Requires Docker daemon restart.

containerd:

- Main file: `/etc/containerd/config.toml`
- Modern registry host config: `/etc/containerd/certs.d/<registry>/hosts.toml`
- CRI plugin must know `config_path`, commonly `/etc/containerd/certs.d`.
- Requires containerd restart; Kubernetes nodes may need careful draining first.

For containerd, prefer `hosts.toml`:

```toml
server = "https://registry-1.docker.io"

[host."https://docker.mirrors.ustc.edu.cn"]
  capabilities = ["pull", "resolve"]
```

Avoid copying Docker's `daemon.json` settings into containerd; they are unrelated.

