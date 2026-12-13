# NixOS 模块化配置

基于 Nix Flakes 的 NixOS 配置仓库，用户环境由 Home Manager 管理。配置按主机、系统模块、用户模块和用户 Home 配置分层，在 WSL、桌面物理机与无头 NAS 之间复用公共部分，只保留必要的硬件和场景差异。所有密钥与密码哈希通过 sops + age 管理，仓库中不含明文。

## 主机

| 主机 | 场景 | flake 属性 |
| --- | --- | --- |
| `wsl` | NixOS-WSL | `.#wsl` |
| `desktop-vm` | VirtualBox 上的桌面测试机 | `.#desktop-vm` |
| `desktop` | 带屏幕的物理机（骨架） | `.#desktop` |
| `nas` | 无屏幕、纯 SSH 的物理机（骨架） | `.#nas` |

`desktop-vm` 与 `desktop` 共用桌面产品层；`desktop` 与 `nas` 尚未生成硬件配置与 bootloader，对应的主机级 secret 也只是占位文件。

## 用户

| 用户 | 角色 | 权限 |
| --- | --- | --- |
| `yori` | 主用账号 | `wheel`，可 sudo |
| `test` | 测试账号 | 不在 `wheel`，不能 sudo |

## 目录结构

```text
.
├── flake.nix            # inputs、mkHost、formatter
├── flake.lock
├── .gitignore
├── .sops.yaml           # age 接收者与按路径的加密规则
├── README.md
├── TODO.md
├── secrets/
│   ├── users/           # users.yaml（密码哈希）、ssh.yaml（登录密钥对）、pi.yaml（pi API key）
│   └── hosts/           # 每台主机专属 secret（wsl 待用，desktop/nas 为占位）
├── hosts/<host>/        # 主机组合入口 + 本机系统软件
├── modules/
│   ├── common/          # 共享系统配置（含 sops 接入、overlay）
│   ├── desktop/         # 桌面产品层（Niri、输入法、桌面工具）
│   ├── hardware/        # 每台主机的硬件/运行环境差异
│   └── users/           # 账号定义（密码哈希与公钥都来自 sops）
└── home/
    ├── common/          # 共享 Home Manager 配置（编辑器、direnv、工具）
    ├── desktop/         # 桌面用户级配置（kitty、waybar、fcitx5、Edge）
    ├── hosts/<host>.nix # 主机相关的用户级配置（桌面 host 只 import home/desktop）
    └── users/<user>/    # 用户私有配置
```

## 分层规则

1. `flake.nix` 只声明 inputs、`mkHost` 与 `formatter`，不写具体系统配置。
2. `hosts/<host>/default.nix` 是主机唯一组合入口，只负责导入公共系统模块、导入对应硬件模块、导入本机系统软件、设置主机名、组装该主机的 Home Manager 用户配置。
3. `modules/hardware/<host>.nix` 只放硬件或运行环境差异，例如 WSL 模块、真实 GPU、VirtualBox guest、NAS 的 SSH 服务。
4. `modules/common/` 放所有主机共享的系统级配置。
5. `modules/users/` 定义账号、组、登录 shell；密码哈希与 SSH 公钥都指向 sops 解密后的运行时路径。
6. `home/common/` 放所有用户共享的 Home Manager 配置。
7. `home/hosts/<host>.nix` 放主机相关的用户级配置。
8. `home/users/<user>/` 放用户私有的 Home Manager 配置。
9. 禁止 host 之间互相导入；需要共享的内容下沉到 `modules/common/` 或 `home/common/`。
10. 禁止在 host 入口中堆放大段软件列表。
11. 非 nixpkgs 26.11 提供的稳定包通过 `pkgs.unstable.<name>` 取用（`modules/common/overlays.nix`）。
12. overlay 只允许新增属性名（如 `unstable`），禁止覆盖 nixpkgs 已有属性名。
13. 外部 flake 提供的 Home Manager 模块（`nhx`、`sops-nix`）通过 `modules/common/home-manager.nix` 的 `home-manager.sharedModules` 引入。
14. 密钥只通过 sops 消费：配置中不出现明文私钥、公钥或密码哈希。
15. 桌面产品层放在 `modules/desktop/`（系统级）与 `home/desktop/`（用户级），`desktop` 与 `desktop-vm` 共用；真机硬件差异留在 `modules/hardware/desktop.nix`，VM 差异留在 `modules/hardware/desktop-vm.nix`。

## 软件包归属

| 软件类型 | 放置位置 |
| --- | --- |
| 所有主机、所有用户都需要的系统工具 | `modules/common/packages.nix` |
| 桌面产品层（DE、输入法、桌面系统工具） | `modules/desktop/` |
| 桌面用户级配置（kitty、waybar、fcitx5、Edge） | `home/desktop/` |
| 仅某类硬件需要的系统软件 | `hosts/<host>/packages.nix` |
| 所有用户都需要的开发工具和用户工具 | `home/common/packages.nix`、`home/common/development.nix` |
| 仅某个用户需要的软件 | `home/users/<user>/packages.nix` |
| 仅某类硬件需要的用户配置 | `home/hosts/<host>.nix` |
| nixpkgs-unstable 提供的稳定包 | `pkgs.unstable.<name>` |

当前包含：

- 系统通用工具：`curl`、`wget`、`git`、`openssh`、`rsync`、`nettools`、`iproute2`、`openssl`、`htop`、`tmux` 等。
- 系统保底编辑器：`nano`（`programs.nano.enable`）。
- 用户通用工具：`ripgrep`、`fd`、`bat`、`fzf`、`yazi`、`just`、`sops`、`age`、`fastfetch`（来自 unstable）。
- 用户通用开发环境：Python、C/C++、LSP、`direnv` + `nix-direnv`（`yori`）、`gh`（`yori`）。Rust 工具链由 `rustup` 按项目安装，nixpkgs 只提供 `rust-analyzer`。
- 编辑器：`steelix`（Helix 的 Steel 分支），由 flake 输入 `nhx` 生成 `~/.config/helix/` 下的 `config.toml`、`languages.toml`、`init.scm`，`EDITOR` / `VISUAL` 指向 `hx`。语言条目覆盖 Nix、Python、C、C++、Rust，Nix 由 `nixd` 求值本 flake 提供补全与文档；`nixd` 使用的仓库路径在 `home/common/nhx.nix` 中以 `flakePath` 硬编码（`/home/yori/nixos-config`），仓库换位置需同步修改。
- Steel 插件（nhx 安装到 `~/.local/share/steel/cogs`）：`steel-pty`（终端，`space t o/h/n/s/k`，终端内 `Shift-Tab` 返回、`Ctrl-Esc` 关闭）、`grove`（文件树，`space e` / `space E`）、`oil`（buffer 内文件管理，`space o` 前缀）、`show-keys`（`space K` 显示按键）、`glyph`（图标库）。
- WSL 专属用户软件：`pi-coding-agent`（来自 unstable）。
- 桌面（`desktop-vm` / `desktop`）：Niri（Wayland）+ greetd/tuigreet，fcitx5 + rime-ice 输入法（雾凇拼音，默认简体，主题 `monospace-dark`：Maple Mono NF CN、圆角、暗色），kitty、waybar、fuzzel、mako、swaybg/swaylock，Edge（unfree，按名字放行）。VM 分辨率 1920x1080，真机占位 2560x1440@120。系统层在 `modules/desktop/`，用户层在 `home/desktop/`。
- Pi coding agent：所有 yori 主机安装（`pkgs.unstable.pi-coding-agent`），只保留 DeepSeek 官方（`deepseek-flash`、`deepseek-v4-pro`）和阿里云 MaaS（`deepseek-v4.1-flash-1017`、`deepseek-v4-pro`）。API key 在 `secrets/users/pi.yaml`，`models.json` / `settings.json` 由 `home/users/yori/pi/` 管理；`settings.json` 以仓库优先 merge，保留 pi 的运行时键。
- `test` 专属用户软件：无。

## 密码与密钥

两把 age 密钥，均在仓库之外，都必须离线备份：

| 密钥 | 路径 | 权限 | 用途 |
| --- | --- | --- | --- |
| 系统级 | `/var/lib/sops-nix/age-system-<host>.key` | `0600 root:root` | 解密密码哈希与 `authorized_keys`；`neededForUsers` 在创建用户前读取 |
| 用户级 | `~/.config/sops/age/age-user-<user>-<host>.key` | `0600 <user>` | Home Manager 以用户身份解密登录密钥对 |

sops 文件与消费方：

| 文件 | 键 | 解密后位置 | 消费方 |
| --- | --- | --- | --- |
| `secrets/users/users.yaml` | `yori-password`、`test-password` | `/run/secrets-for-users/<name>`（0400） | `hashedPasswordFile` |
| `secrets/users/ssh.yaml` | `id_ed25519`、`id_ed25519.pub` | `~/.ssh/id_ed25519`（0600）、`~/.ssh/id_ed25519.pub`（0644） | ssh / git |
| `secrets/users/ssh.yaml` | `authorized_keys` | `/run/secrets/ssh/authorized_keys-yori`（0400） | `services.openssh.authorizedKeysFiles`（nas） |
| `secrets/users/pi.yaml` | `auth.json` | `~/.pi/agent/auth.json`（0600） | pi 的 DeepSeek / Aliyun MaaS API key |

`desktop` 与 `desktop-vm` 的 age 公钥已写入 `.sops.yaml`，`users.yaml` 与 `ssh.yaml` 也已通过 `sops updatekeys` 加入对应接收者。私钥暂存在 WSL 的 `~/nixos-keys/`，部署时复制到目标路径：

| 主机 | 系统级私钥目标 | 用户级私钥目标 |
| --- | --- | --- |
| `desktop` | `/var/lib/sops-nix/age-system-desktop.key` | `~/.config/sops/age/age-user-yori-desktop.key` |
| `desktop-vm` | `/var/lib/sops-nix/age-system-desktop-vm.key` | `~/.config/sops/age/age-user-yori-desktop-vm.key` |

两把私钥都必须权限 `0600`，系统级归 `root:root`，用户级归 `yori`，并离线备份。

日常操作：

```bash
# 系统级 secret（root 密钥，必须显式指定）
sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-wsl.key \
  sops -d secrets/users/users.yaml
sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-wsl.key \
  EDITOR="$(command -v hx)" sops secrets/users/users.yaml

# 用户级 secret（fish 已导出 SOPS_AGE_KEY_FILE，无需额外参数）
sops secrets/users/ssh.yaml
```

- 新增 secret：在 `secrets/` 下建文件（`.sops.yaml` 的 `path_regex` 决定接收者），`sops -e -i` 加密，再在 `modules/common/sops.nix` 或 Home Manager 侧声明 `sops.secrets.<name>`。
- 改密码：`openssl passwd -6` 生成新哈希，按上面的方式编辑 `secrets/users/users.yaml`，然后 switch。
- 换 SSH 密钥：`ssh-keygen` 生成新密钥对，更新 `ssh.yaml` 的三个键，并把新公钥加到 GitHub/服务器。
- 改接收者（加机器、轮换密钥）：改 `.sops.yaml` 后执行 `sops updatekeys -y <file>`。
- `authorized_keys` 依赖 sops 解密，链路失败时无法用公钥登录；`nas` 有控制台兜底。
- 部署 `nas` 前需要把它的 age 公钥加进 `secrets/users/ssh.yaml` 的接收者，否则该机解不开登录公钥。

## 版本策略

- nixpkgs：`nixos-26.11`
- Home Manager：`release-26.11`
- NixOS-WSL：`release-26.11`
- `nhx`：flake 输入，URL 锁定在具体 rev；其 `nixpkgs` 设为 `follows`。编辑器配置由它生成。
- `sops-nix`：flake 输入，负责 activation 阶段的 secret 解密。
- 桌面：Niri、kitty、waybar、fuzzel、mako、fcitx5 + rime-ice 均取自 26.11；Edge 使用 nixpkgs 的 `microsoft-edge`（unfree，`modules/common/base.nix` 按名字放行）。
- `steelix`：nixpkgs 的 `pkgs.steelix`（Helix `steel-event-system` 分支 + `steel,git`）。nixpkgs 的 steelix runtime 只含 grammars/queries，`home/common/nhx.nix` 另行拼一个带 themes 与 tutor 的 runtime 并重新包装 `hx`。
- `steel-pty`：nhx 标记为 unfree，`modules/common/base.nix` 按名字放行；Rust cdylib 无二进制缓存，首次 switch 需本地编译。
- `fastfetch`、`typst`：取自 26.11（分别 2.71.0 / 0.15.1）。
- `pi-coding-agent`：来自 `nixpkgs-unstable`（26.11 是 1.6.0，unstable 是 1.6.1），经 `pkgs.unstable` 取用。
- `steel-language-server`：nixpkgs 提供，供 `.scm` 文件使用。
- `system.stateVersion` / `home.stateVersion`：`26.05`（安装时的版本，用于数据迁移，不随 nixpkgs 升级变化）。

单独升级某个来源：

```bash
nix flake update nixpkgs-unstable   # 只动 unstable 包
```

`nhx` 锁定在具体 rev，升级时改 `flake.nix` 中的 rev 再 `nix flake update nhx`。

## 格式化

所有 `.nix` 文件由 nixfmt 格式化，通过 flake 的 `formatter` 输出提供：

```bash
nix fmt            # 格式化整棵仓库
nix fmt -- --ci    # 只检查，不写回
```

## desktop-vm

Windows 上的 VirtualBox 测试机，flake 属性 `.#desktop-vm`。它与 `desktop` 共用 `modules/desktop/` 和 `home/desktop/`，只额外导入 `modules/hardware/desktop-vm.nix`（VirtualBox guest）与本机的 `hardware-configuration.nix`。

首次部署：

1. 在 VirtualBox 里用 UEFI 安装 NixOS，把仓库 clone 到 `/home/yori/nixos-config`。若 systemd-boot 写入 EFI 变量失败，把 `hosts/desktop-vm/default.nix` 里的 `boot.loader.efi.canTouchEfiVariables` 改为 `false`。
2. 在 VM 内执行 `sudo nixos-generate-config --show-hardware-config`，用输出替换 `hosts/desktop-vm/hardware-configuration.nix`。仓库里已经提交了 desktop-vm 的实际 UUID；重装系统后需要重新生成。
3. 准备 sops 密钥，hostname 为 `desktop-vm`：
   - `/var/lib/sops-nix/age-system-desktop-vm.key`（`0600 root:root`）
   - `~/.config/sops/age/age-user-yori-desktop-vm.key`（`0600 yori`）
   测试阶段可以复制 wsl 的两把私钥并改名；真机 `desktop` 再生成独立密钥。
4. `sudo nixos-rebuild switch --flake .#desktop-vm`。
5. 验证：Niri 会话、fcitx5 + rime-ice、kitty、Edge、音频、网络。若 Niri 起不来，先检查 `ls /dev/dri` 与 `dmesg | grep -i -E 'drm|vbox|vmwgfx'`。

## 构建与切换

以下命令均在仓库根目录执行：

```bash
nix flake update                                  # 更新输入

sudo nixos-rebuild build --flake .#wsl            # 只构建，不激活
sudo nixos-rebuild switch --flake .#wsl           # 构建并激活
sudo nixos-rebuild switch --rollback              # 回滚到上一代

sudo nixos-rebuild build --flake .#desktop-vm     # VirtualBox 测试机
sudo nixos-rebuild switch --flake .#desktop-vm

sudo nixos-rebuild build --flake .#desktop        # desktop / nas 同用法
sudo nixos-rebuild build --flake .#nas
```

## 重部署

### 保留 age 密钥（常规重装 / 迁移）

前提：两把 age 私钥的离线备份 + 仓库。

1. 安装系统并保持可联网（WSL 用 NixOS-WSL 安装器，物理机用 live ISO）。
2. **在第一次 `nixos-rebuild switch` 之前**恢复密钥到原位：

   ```bash
   sudo install -Dm600 -o root -g root age-system-wsl.key /var/lib/sops-nix/age-system-wsl.key
   install -Dm600 age-user-yori-wsl.key ~/.config/sops/age/age-user-yori-wsl.key
   ```

3. 把仓库 clone 到 `/home/yori/nixos-config`（`flakePath` 指向这里；换路径要改 `home/common/nhx.nix`）。
4. `sudo nixos-rebuild switch --flake .#wsl`。
5. 验证：`sudo -k && sudo true`（sops 解出的密码哈希生效）、`ls -l ~/.ssh/id_ed25519`、`ssh -T git@github.com`。

密钥缺失时 activation 无法解密 `neededForUsers` 的 secret，用户密码与 `authorized_keys` 会为空；此时系统仍停留在旧 generation，补齐密钥后重跑 switch 即可。

### 没有 age 密钥（重新生成全部凭据）

除了重装系统，还要重新生成 age 密钥、SSH 密钥对与密码哈希，并轮换外部凭据。

1. 在任意可运行 nix 的环境准备工具：`nix shell nixpkgs#sops nixpkgs#age nixpkgs#openssh`。
2. 生成两把新 age 密钥并放到目标路径（`/var/lib/sops-nix/age-system-wsl.key`、`~/.config/sops/age/age-user-yori-wsl.key`），记录输出里的公钥：

   ```bash
   sudo mkdir -p /var/lib/sops-nix
   sudo age-keygen -o /var/lib/sops-nix/age-system-wsl.key
   sudo chmod 600 /var/lib/sops-nix/age-system-wsl.key
   age-keygen -o ~/.config/sops/age/age-user-yori-wsl.key
   age-keygen -y /var/lib/sops-nix/age-system-wsl.key   # 系统公钥
   age-keygen -y ~/.config/sops/age/age-user-yori-wsl.key
   ```

3. 把两个新公钥替换进 `.sops.yaml` 的 `&wsl` 与 `&yori`。
4. 重新生成凭据并重建两个 sops 文件（旧文件已无法解密，属于整文件重建，不是 `updatekeys`）：
   - 密码哈希：`openssl passwd -6`，得到 `yori-password`、`test-password`。
   - SSH 密钥对：`ssh-keygen -t ed25519 -C "<注释>" -f ~/.ssh/id_ed25519`，取 `id_ed25519.pub` 内容作为 `id_ed25519.pub` 与 `authorized_keys` 两个键。
   - 明文写在 tmpfs（如 `$XDG_RUNTIME_DIR`），`sops -e` 加密到 `secrets/users/{users,ssh}.yaml`，随后删除明文。`ssh.yaml` 需要三个键：`id_ed25519`、`id_ed25519.pub`、`authorized_keys`。
5. 把新公钥加到 GitHub（SSH keys）以及其它服务器的 `authorized_keys`，并删除旧公钥。
6. clone 仓库到 `/home/yori/nixos-config`，`sudo nixos-rebuild switch --flake .#wsl`，验证登录与 `ssh -T git@github.com`。
7. 轮换外部凭据：GitHub token、NAS host key、其它 API token；这些值同样写入 `secrets/` 后再使用。
8. 旧仓库历史中仍有旧的加密文件（无法解密，但占空间）；如需彻底移除以新仓库替代。