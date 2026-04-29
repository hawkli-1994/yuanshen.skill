# 源神 skill

源神是给 Codex/Claude/Cursor 这类 agent 使用的国内服务器网络修复 skill。它帮助 agent 在 Linux 服务器上诊断并配置常见开发工具的镜像源，包括 apt、pip、npm/yarn/pnpm、Cargo、Go、Docker、containerd、conda、Hugging Face 等。

核心原则：

- 默认只诊断和列计划，不直接改系统。
- 所有脚本执行修改时都需要显式传入 `--apply`。
- 修改配置前统一备份到 `~/.yuanshen-backup/<timestamp>/`。
- GitHub 代理类方案只提供参考，不默认写入配置。

## 使用

将 `yuanshen.skill/` 安装为 Codex skill，或在仓库里直接让 agent 读取：

```bash
cd yuanshen.skill
bash scripts/detect.sh
bash scripts/mirrors/pip.sh --apply
bash scripts/mirrors/npm.sh --apply
```

一键脚本适合新机器初始化：

```bash
bash yuanshen.skill/examples/one-click-setup.sh --plan
bash yuanshen.skill/examples/one-click-setup.sh --apply
```

## 发布建议

推荐仓库名：`yuanshen.skill`

推荐首个版本：

- `v0.1.0`: apt、pip、npm、Docker、Hugging Face、备份与回滚
- `v0.2.0`: Cargo、Go、containerd、conda、apk
- `v0.3.0`: 云厂商内网源、测速、更多故障诊断

## 参考

- 清华 TUNA PyPI 帮助：https://mirrors.tuna.tsinghua.edu.cn/help/pypi/
- npmmirror：https://github.com/npmmirror
- RsProxy：https://rsproxy.cn/
- containerd registry hosts：https://github.com/containerd/containerd/blob/main/docs/hosts.md
- Ubuntu deb822 sources：https://discourse.ubuntu.com/t/spec-apt-deb822-sources-by-default/29333

