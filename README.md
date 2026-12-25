# nixos-config

个人 NixOS 配置仓库：Flakes + Home Manager，一套配置覆盖三台主机。密码、SSH 私钥、
API key 等全部经 sops + age 加密，仓库里没有明文。

## 主机

| 主机 | 场景 | flake 属性 |
| --- | --- | --- |
| `wsl` | NixOS-WSL | `.#wsl` |
| `desktop` | Acer Swift SF313-53 笔记本，niri 桌面 | `.#desktop` |
| `nas` | 无屏幕、纯 SSH；尚未生成硬件配置与 bootloader | `.#nas` |

## 用户

| 用户 | 权限 |
| --- | --- |
| `yori` | 主用账号，`wheel`，`uid = 1000` |
| `test` | 测试账号，不能 sudo，`uid = 1001` |

## 使用

在仓库根目录执行：

```bash
sudo nixos-rebuild switch --flake .#desktop   # 或 .#wsl / .#nas
sudo nixos-rebuild build --flake .#desktop    # 只构建，不激活
nix fmt -- --ci                               # 检查 nixfmt 格式
```

首次部署、重装与升级见 [doc/deploy.md](doc/deploy.md)。

## 目录

```text
flake.nix        inputs、mkHost、formatter
hosts/<host>/    主机入口：导入模块、主机名、该机的 Home Manager 用户
modules/         系统级模块：common / desktop / hardware / users
home/            Home Manager 配置：common / desktop / hosts / users
pkgs/            仓库内自维护的包
secrets/         sops 加密的 secret（只有 yaml）
doc/             使用文档
```

## 文档

| 文档 | 内容 |
| --- | --- |
| [doc/deploy.md](doc/deploy.md) | 构建、升级、重装与迁移 |
| [doc/secrets.md](doc/secrets.md) | sops/age 密钥、日常操作、权限检查 |
| [doc/desktop.md](doc/desktop.md) | desktop 的硬件细节、桌面组件、Clashix |
| [doc/niri-keybindings.md](doc/niri-keybindings.md) | niri 全部快捷键 |
| [AGENTS.md](AGENTS.md) | 仓库约定：分层、软件包归属、提交规范 |
