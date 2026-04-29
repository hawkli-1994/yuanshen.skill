# 镜像源对照表

这些地址会变化；使用前优先跑 `scripts/speedtest.sh` 或访问镜像站帮助页确认。

## apt

Ubuntu:

- TUNA: `https://mirrors.tuna.tsinghua.edu.cn/ubuntu/`
- USTC: `https://mirrors.ustc.edu.cn/ubuntu/`
- Aliyun: `https://mirrors.aliyun.com/ubuntu/`
- Tencent: `https://mirrors.cloud.tencent.com/ubuntu/`
- Huawei: `https://repo.huaweicloud.com/ubuntu/`

Debian:

- TUNA: `https://mirrors.tuna.tsinghua.edu.cn/debian/`
- USTC: `https://mirrors.ustc.edu.cn/debian/`
- Aliyun: `https://mirrors.aliyun.com/debian/`
- Tencent: `https://mirrors.cloud.tencent.com/debian/`
- Huawei: `https://repo.huaweicloud.com/debian/`

Alpine:

- TUNA: `https://mirrors.tuna.tsinghua.edu.cn/alpine/`
- USTC: `https://mirrors.ustc.edu.cn/alpine/`
- Aliyun: `https://mirrors.aliyun.com/alpine/`

## language package managers

- pip TUNA: `https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple`
- pip Aliyun: `https://mirrors.aliyun.com/pypi/simple/`
- npm: `https://registry.npmmirror.com/`
- Cargo RsProxy sparse: `sparse+https://rsproxy.cn/index/`
- Go: `https://goproxy.cn,direct`
- conda TUNA: `https://mirrors.tuna.tsinghua.edu.cn/anaconda/`
- Hugging Face: `HF_ENDPOINT=https://hf-mirror.com`

## containers

Docker daemon uses `/etc/docker/daemon.json` and `registry-mirrors`.

Common Docker Hub mirror candidates:

- USTC: `https://docker.mirrors.ustc.edu.cn/`
- DaoCloud public mirror: `https://docker.m.daocloud.io`
- Tencent cloud mirror: `https://mirror.ccs.tencentyun.com`

containerd should prefer `/etc/containerd/certs.d/docker.io/hosts.toml` plus CRI `config_path`; see `containerd-vs-docker.md`.

