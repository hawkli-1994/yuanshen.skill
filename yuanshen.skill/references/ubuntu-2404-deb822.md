# Ubuntu 24.04+ apt deb822

Ubuntu 24.04 moved the default Ubuntu archive configuration from classic one-line `.list` files toward deb822 `.sources` files, typically:

```text
/etc/apt/sources.list.d/ubuntu.sources
```

Do not assume `/etc/apt/sources.list` is authoritative. Check both:

```bash
ls -l /etc/apt/sources.list /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources 2>/dev/null
```

deb822 entries use fields such as:

```text
Types: deb
URIs: https://mirrors.tuna.tsinghua.edu.cn/ubuntu/
Suites: noble noble-updates noble-backports
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
```

For source switching, preserve `Types`, `Suites`, `Components`, `Signed-By`, `Architectures`, and custom fields. Only replace `URIs` unless rebuilding a broken file from scratch.

