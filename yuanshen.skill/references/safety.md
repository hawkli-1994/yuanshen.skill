# 安全策略

源神默认面向生产服务器也能安全使用：

- 先诊断，再计划，再应用。
- 修改必须备份。
- 不覆盖私有源、私有 registry、公司代理配置。
- 不默认配置 GitHub 全局代理 rewrite。
- 不把 token、用户名、私有域名写入公开日志。

高风险场景需要先向用户确认：

- Kubernetes 节点上的 containerd 重启。
- 生产 Docker daemon 重启。
- CI runner 的全局 npm/pip/git 配置。
- 已存在公司内网源或认证 registry。
- `/etc/apt/sources.list.d/` 中存在大量第三方源。

