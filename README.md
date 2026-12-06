# NixOS 模块化配置

本项目是一个基于 Nix Flakes 的 NixOS 配置仓库，使用 Home Manager 管理用户环境。配置按主机、系统模块、用户模块和用户 Home 配置分层，在 WSL、桌面物理机与无头 NAS 之间复用公共部分，只保留必要的硬件和场景差异。

## 主机

| 主机 | 场景 | flake 属性 |
| --- | --- | --- |
| `wsl` | NixOS-WSL | `.#wsl` |
| `desktop` | 带屏幕的物理机 | `.#desktop` |
| `nas` | 无屏幕、纯 SSH 的物理机 | `.#nas` |

`desktop` 与 `nas` 目前是配置骨架，待目标机器生成硬件配置后再完善。

## 用户

| 用户 | 角色 | 权限 |
| --- | --- | --- |
| `yori` | 主用账号 | `wheel`，可 sudo |
| `test` | 测试账号 | 不在 `wheel`，默认不能 sudo |

## 目录结构

```text
.
├── flake.nix
├── flake.lock
├── .gitignore
├── .sops.yaml
├── README.md
├── TODO.md
├── secrets/
├── hosts/
│   ├── wsl/
│   ├── desktop/
│   └── nas/
├── modules/
│   ├── common/
│   ├── hardware/
│   └── users/
└── home/
    ├── common/
    ├── hosts/
    └── users/
```

`secrets/` 保存密码哈希文件。配置中通过仓库内相对路径引用这些文件，文件作为配置的一部分参与版本管理与 Nix 求值。

## 分层规则

1. `flake.nix` 只声明 inputs 与 `nixosConfigurations`，不写具体系统配置。
2. `hosts/<host>/default.nix` 是主机唯一组合入口，只负责：
   - 导入公共系统模块
   - 导入对应硬件模块
   - 导入本机系统软件
   - 设置主机名
   - 组装该主机的 Home Manager 用户配置
3. `modules/hardware/<host>.nix` 只放硬件或运行环境差异，例如 WSL 模块、桌面图形骨架、NAS 的 SSH 服务。
4. `modules/common/` 放所有主机共享的系统级配置。
5. `modules/users/` 定义系统账号、组、登录 shell、密码哈希文件和 SSH 公钥。
6. `home/common/` 放所有用户共享的 Home Manager 配置。
7. `home/hosts/<host>.nix` 放主机相关的用户级配置。
8. `home/users/<user>/` 放用户私有的 Home Manager 配置。
9. 禁止 host 之间互相导入；需要共享的内容下沉到 `modules/common/` 或 `home/common/`。
10. 禁止在 host 入口中堆放大段软件列表。
11. 非 nixpkgs 26.05 提供的稳定版软件通过 `pkgs.unstable.<name>` 取用（`modules/common/overlays.nix`）。
12. overlay 只允许新增属性名（如 `unstable`），禁止覆盖 nixpkgs 已有属性名，避免污染依赖闭包。
13. 外部 flake 提供的 Home Manager 模块（如 `nhx`）通过 `modules/common/home-manager.nix` 的 `home-manager.sharedModules` 引入，对所有用户生效。

## 软件包归属

| 软件类型 | 放置位置 |
| --- | --- |
| 所有主机、所有用户都需要的系统工具 | `modules/common/packages.nix` |
| 仅某类硬件需要的系统软件 | `hosts/<host>/packages.nix` |
| 所有用户都需要的开发工具和用户工具 | `home/common/packages.nix`、`home/common/development.nix` |
| 仅某个用户需要的软件 | `home/users/<user>/packages.nix` |
| 仅某类硬件需要的用户配置 | `home/hosts/<host>.nix` |
| nixpkgs-unstable 提供的稳定包 | `pkgs.unstable.<name>` |

当前包含：

- 系统通用工具：`curl`、`wget`、`git`、`openssh`、`rsync`、`nettools`、`iproute2`、`openssl`、`htop`、`tmux` 等。
- 系统保底编辑器：`nano`（`programs.nano.enable`）。
- 用户通用开发环境：Python、C/C++、LSP、`ripgrep`、`fd`、`bat`、`fzf`、`just`。Rust 工具链用 `rustup` 按项目安装（`rust-toolchain.toml`、裸机 riscv 目标等场景），nixpkgs 只提供 `rust-analyzer` 给编辑器使用。
- 编辑器：`steelix`（带 Steel 插件支持的 Helix 分支），配置写在 `home/common/nhx.nix`，由 nhx 生成 `~/.config/helix/` 下的 `config.toml`、`languages.toml`、`init.scm`，`EDITOR` / `VISUAL` 指向 `hx`。语言条目覆盖 Nix、Python、C、C++、Rust，其中 Nix 由 `nixd` 求值本 flake 提供选项补全与文档。`nixd` 需要的仓库路径在 `home/common/nhx.nix` 中以 `flakePath` 硬编码（`/home/yori/nixos-config`），这是本仓库唯一的绝对路径例外，仓库换位置时需要同步修改。
- Steel 插件（均由 nhx 安装到 `~/.local/share/steel/cogs`）：
  - `steel-pty`：内置终端，`space t o` 打开（已有实例则切回），`space t h` 隐藏、`space t n` 新建、`space t s` 切换、`space t k` 结束；`Shift-Tab` 切回编辑器。
  - `grove`：侧边文件树（依赖自动装上 `devicons`），`Space e` 聚焦、`Space E` 切换 always/focused；启动参数在 `programs.nhx.steel.extra`。
  - `oil`：buffer 内文件管理器（依赖自动装上 `notify`），`Space o` 开头的键位见 `home/common/nhx.nix`。
  - `show-keys`：屏幕上实时显示按下的键（入口路径是 `showkeys/showkeys.scm`）。
  - `glyph`：共享图标库，作为其他插件的依赖。
- 目录级环境加载：`direnv` + `nix-direnv`（仅 `yori`），配置在 `home/users/yori/direnv.nix`；项目里用 `.envrc` 写 `use flake` 即可。
- WSL 专属用户软件：`pi-coding-agent`（来自 `nixpkgs-unstable`，经 `pkgs.unstable`）。
- `yori` 专属用户软件：`gh`。
- `test` 专属用户软件：暂空。

## 密码与密钥

- 密码哈希（`openssl passwd -6` 生成的 SHA-512 crypt）保存在 `secrets/users/users.yaml`，由 sops 用 age 加密后入库；明文哈希不进 git，也不进 nix store。
- 解密在 activation 阶段完成：sops-nix 读取 `/var/lib/sops-nix/age-system-<host>.key`（`0600 root:root`），把 secret 写到 `/run/secrets-for-users/<name>`（`0400`），`hashedPasswordFile` 指向该路径。
- age 私钥在仓库之外，必须做离线备份；丢了就无法解密任何 secret。
- 密钥只有 root 可读，因此手工解密/编辑都要加 sudo 并显式指定密钥：
  ```bash
  sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-wsl.key sops -d secrets/users/users.yaml
  sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-wsl.key EDITOR="$(command -v hx)" sops secrets/users/users.yaml
  ```
- 登录用 SSH 私钥与公钥都存放在 `secrets/users/ssh.yaml`（recipients：系统密钥 + yori 的用户级密钥）。解密后 `~/.ssh/id_ed25519`（0600）是 sops-nix 维护的符号链接，指向 `/run/user/<uid>/secrets.d/...`；`~/.ssh/id_ed25519.pub`（0644）同样由 sops-nix 写入，便于日后取用。
- `~/.config/sops/age/age-user-<user>-<host>.key` 需要离线备份；用户环境已导出 `SOPS_AGE_KEY_FILE` 指向它，所以 `sops` 命令无需额外参数即可加解密用户级 secret。
- desktop / nas 的主机级 secret 目前只是占位文件（`secrets/hosts/{desktop,nas}.yaml` 只有注释与操作步骤），`.sops.yaml` 里对应规则保持注释状态，部署那两台时再启用。
- 新增 secret：在 `secrets/` 下建文件（`.sops.yaml` 的 `path_regex` 决定加密给谁），再在 `modules/common/sops.nix` 或 Home Manager 侧声明 `sops.secrets.<name>`。
- 登录公钥也不写在 Nix 配置里：`secrets/users/ssh.yaml` 的 `authorized_keys` 键在 activation 阶段解密到 `/run/secrets/ssh/authorized_keys-yori`（`0400`），由 `services.openssh.authorizedKeysFiles` 读取。仓库与 nix store 中都没有明文公钥。
- 代价：该链路失败时无法用这把公钥登录。`nas` 具备控制台兜底，因此这个风险已接受；部署 nas 前仍需把它的 age 公钥加进 `secrets/users/ssh.yaml` 的 recipients（否则解不开）。
- `test` 默认不在 `wheel` 组；如需 sudo，把 `modules/users/test.nix` 的 `extraGroups` 改为 `[ "wheel" ]`。
- NAS 仅允许公钥登录，部署前需要在 `modules/users/yori.nix` 中填写 SSH 公钥。

## 版本策略

- nixpkgs：`nixos-26.05`
- Home Manager：`release-26.05`
- NixOS-WSL：`release-26.05`
- 编辑器：`steelix`，取自 nixpkgs 26.05 的 `pkgs.steelix`（Helix 的 `steel-event-system` 分支 + `steel,git` feature），本体命中二进制缓存。nixpkgs 的 steelix runtime 只含 grammars/queries，`home/common/nhx.nix` 拼一个带 themes 与 tutor 的完整 runtime 重新包装 `hx`（只重打包，不重建）。
- 编辑器配置与插件：flake 输入 `nhx`（`Ra77a3l3-jar/nhx`，URL 锁定在具体 rev；其 `nixpkgs` 设为 `follows`，不引入第二份 nixpkgs）。本仓库不使用 `programs.helix`，两者都写 `config.toml`。
- `sops-nix`：flake 输入，用于解密 age 加密的 secret（`sops.age.keyFile = /var/lib/sops-nix/age-system-<host>.key`）；密钥本身在仓库之外。
- `steel-pty` 插件：nhx 将其标记为 unfree，`modules/common/base.nix` 用 `allowUnfreePredicate` 只按名字放行。它是 Rust cdylib，**无二进制缓存**，首次 switch 需本地编译（含 vendored cargo 依赖）。
- `steel-language-server`：nixpkgs 提供，供 `.scm` 文件使用（nhx 生成的 `init.scm` 会 `define-lsp`）。
- `fastfetch`：来自 `nixpkgs-unstable`（2.71.0），经 `pkgs.unstable` 取用；26.05 自带的 2.63.1 在 WSL 2.9.3+ 上会把 `/mnt/wslg/versions.txt` 整段当成 WM 版本号，上游 `81738aa3` 已修复。
- `pi-coding-agent`：来自 `nixpkgs-unstable`，经 `modules/common/overlays.nix` 暴露为 `pkgs.unstable.pi-coding-agent`，命中官方二进制缓存。
- `system.stateVersion`：`26.05`
- `home.stateVersion`：`26.05`

`stateVersion` 不应随意修改。升级到新版本时，应同时评估 flake 输入、`stateVersion` 与硬件配置。

单独升级某个来源，避免全量更新带来的无谓重编译：

```bash
nix flake update nixpkgs-unstable   # 只动 unstable 包
```

`nhx` 的 URL 锁定在具体 rev，升级时把 `flake.nix` 里的 rev 换掉，再 `nix flake update nhx`。

## 格式化

所有 `.nix` 文件统一由 nixfmt（RFC 风格）格式化，通过 flake 的 `formatter` 输出提供：

```bash
# 格式化整棵仓库
nix fmt

# 只检查、不写回（有需要格式化的文件时退出码非 0）
nix fmt -- --ci
```

## 构建与切换

以下命令均在仓库根目录执行：

```bash
# 更新 flake 输入
nix flake update

# 构建 WSL 配置，不激活
sudo nixos-rebuild build --flake .#wsl

# 切换 WSL 配置
sudo nixos-rebuild switch --flake .#wsl

# 其他主机
sudo nixos-rebuild build --flake .#desktop
sudo nixos-rebuild build --flake .#nas

# 回滚到上一个 generation
sudo nixos-rebuild switch --rollback
```
