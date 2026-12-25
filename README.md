# NixOS 模块化配置

基于 Nix Flakes 的 NixOS 配置仓库，用户环境由 Home Manager 管理。配置按主机、系统模块、用户模块和用户 Home 配置分层，在 WSL、桌面物理机与无头 NAS 之间复用公共部分，只保留必要的硬件和场景差异。所有密钥与密码哈希通过 sops + age 管理，仓库中不含明文。

## 主机

| 主机 | 场景 | flake 属性 |
| --- | --- | --- |
| `wsl` | NixOS-WSL | `.#wsl` |
| `desktop` | 笔记本（Acer Swift SF313-53，Niri 桌面） | `.#desktop` |
| `nas` | 无屏幕、纯 SSH 的物理机（骨架） | `.#nas` |

`desktop` 运行在 Acer Swift SF313-53，`hardware-configuration.nix` 与 systemd-boot 均为实际配置。`nas` 尚未生成硬件配置与 bootloader，主机级 secret 为空占位。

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
├── doc/                 # 使用文档（niri 完整快捷键等）
├── pkgs/                # 仓库内自行维护的软件包
├── secrets/
│   ├── users/           # users.yaml（密码哈希）、ssh.yaml（登录密钥对）、pi.yaml、clashix.yaml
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
3. `modules/hardware/<host>.nix` 只放硬件或运行环境差异，例如 WSL 模块、真实 GPU、NAS 的 SSH 服务。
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
15. 桌面产品层放在 `modules/desktop/`（系统级）与 `home/desktop/`（用户级）；真机硬件差异留在 `modules/hardware/desktop.nix`。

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
| 仓库内自行维护的最新版软件 | `pkgs/latest/<name>` |

当前包含：

- 系统通用工具：`curl`、`wget`、`git`、`openssh`、`rsync`、`nettools`、`iproute2`、`openssl`、`htop`、`tmux` 等。
- 系统保底编辑器：`nano`（`programs.nano.enable`）。
- 用户通用工具：`ripgrep`、`fd`、`bat`、`fzf`、`yazi`、`just`、`sops`、`age`、`fastfetch`（来自 unstable）。
- 用户通用开发环境：Python、C/C++、LSP、`direnv` + `nix-direnv`（`yori`）、`gh`（`yori`）。Rust 工具链由 `rustup` 按项目安装，nixpkgs 只提供 `rust-analyzer`。
- 编辑器：`steelix`（Helix 的 Steel 分支），由 flake 输入 `nhx` 生成 `~/.config/helix/` 下的 `config.toml`、`languages.toml`、`init.scm`，`EDITOR` / `VISUAL` 指向 `hx`。语言条目覆盖 Nix、Python、C、C++、Rust，Nix 由 `nixd` 求值本 flake 提供补全与文档；`nixd` 使用的仓库路径在 `home/common/nhx.nix` 中以 `flakePath` 硬编码（`/home/yori/nixos-config`），仓库换位置需同步修改。
- Steel 插件（nhx 安装到 `~/.local/share/steel/cogs`）：`steel-pty`（终端，`space t o/h/n/s/k`，终端内 `Shift-Tab` 返回、`Ctrl-Esc` 关闭）、`grove`（文件树，`space e` / `space E`）、`oil`（buffer 内文件管理，`space o` 前缀）、`show-keys`（`space K` 显示按键）、`glyph`（图标库）。
- 桌面（`desktop`）：Niri（Wayland）+ greetd/tuigreet，fcitx5 + rime-ice 输入法（雾凇拼音，默认简体，主题 `monospace-dark`：Maple Mono NF CN、圆角、暗色），kitty、waybar、fuzzel、mako、swaybg/swaylock，Edge（unfree，按名字放行），Clashix（声明式 Mihomo + Web 面板），go-musicfox（网易云音乐 TUI，自行维护到 5.4.0），PrismLauncher（Minecraft 启动器）。当前设备 Acer Swift SF313-53 内屏为 `eDP-1` 2256x1504@59.999、1.5 倍缩放。系统层在 `modules/desktop/`，用户层在 `home/desktop/`。完整键位表见 [`doc/niri-keybindings.md`](doc/niri-keybindings.md)。
- Pi coding agent：所有 yori 主机安装（`pkgs.unstable.pi-coding-agent`），只保留 DeepSeek 官方（`deepseek-flash`、`deepseek-v4-pro`）和阿里云 MaaS（`deepseek-v4.1-flash-1017`、`deepseek-v4-pro`）。API key 在 `secrets/users/pi.yaml`，`models.json` / `settings.json` 由 `home/users/yori/pi/` 管理；`settings.json` 以仓库优先 merge，保留 pi 的运行时键。
- `test` 专属用户软件：无。

## Clashix

桌面使用 `programs.clashix` 运行声明式 Mihomo：

- mixed 端口 `7890`，HTTP `7891`，SOCKS5 `7892`
- 控制器 `127.0.0.1:9090`
- Zashboard 面板 `http://127.0.0.1:8080`，只绑定本机
- 默认启动代理，但 TUN 默认关闭
- TUN 状态保存在 `/run/clashix/tun-enabled`，重启后回到 TUN 关闭
- Waybar 的 `custom/clashix` 显示 `PROXY` / `TUN` / `OFF`
  - 左键：切换 TUN
  - 右键：打开面板
  - 中键：重启 Clashix
- TUN 切换后已经打开的 Edge 需要完全退出再重开；新启动的 Edge 会使用当前路由

订阅 URL 和控制器 secret 存放在 `secrets/users/clashix.yaml`，由 sops 解密到 `/run/secrets/clashix/`。`clashix-subscription.timer` 每天从 sops 中的 URL 拉取订阅并保留 TUN 当前状态。

手动刷新订阅：

```bash
sudo systemctl start clashix-update
journalctl -u clashix-update -b -n 20 --no-pager
```

成功后 `clashix.service` 会自动重启，TUN 状态保持不变。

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
| `secrets/users/clashix.yaml` | `subscription-url`、`controller-secret` | `/run/secrets/clashix/`（0400） | Clashix 订阅更新与控制器鉴权 |

`.sops.yaml` 的接收者包含 `desktop`；`users.yaml`、`ssh.yaml`、`pi.yaml` 已加密到对应接收者。私钥只保存在离线备份与目标主机的目标路径上（不在仓库）：

| 主机 | 系统级私钥目标 | 用户级私钥目标 |
| --- | --- | --- |
| `desktop` | `/var/lib/sops-nix/age-system-desktop.key` | `~/.config/sops/age/age-user-yori-desktop.key` |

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

## 权限检查

Home Manager 以 `yori` 身份写家目录，相关路径权限应满足：

```bash
ls -ld /home /home/yori ~ ~/.config ~/.local ~/.cache ~/.ssh
find /home/yori -xdev \( ! -user yori -o ! -group users \) -printf '%M %u:%g %p\n'
ls -ld ~/.config/sops/age ~/.config/sops-nix ~/.pi/agent
ls -l ~/.config/sops/age/*.key ~/.ssh/id_ed25519*
sudo ls -ld /var/lib/sops-nix
sudo ls -l /var/lib/sops-nix
```

期望值：

| 路径 | 属主/权限 |
| --- | --- |
| `/home` | `root:root 755`（不能归 `yori`，否则可操作其他用户家目录） |
| `/home/yori` | `yori:users 700` |
| `~/.config`、`~/.local` | `yori:users`，可写 |
| `~/.cache`、`~/.ssh` | `700` |
| `~/.config/sops/age` | `700`，其中 `*.key` 为 `600` |
| `/var/lib/sops-nix` | `root:root 700`，其中 `age-system-desktop.key` 为 `600` |
| `~/.pi/agent` | `700`，其中 `auth.json` 为 `600` |

家目录里除了指向 `/nix/store` 的符号链接外，不应出现 `root` 拥有的文件或目录。

权限调整命令：

```bash
sudo chown root:root /home
sudo chmod 755 /home
sudo chmod 700 /var/lib/sops-nix
chmod 700 ~/.ssh
```

## 版本策略

- nixpkgs：`nixos-26.11`
- Home Manager：`release-26.11`
- NixOS-WSL：`release-26.11`
- `nhx`：flake 输入，URL 锁定在具体 rev；其 `nixpkgs` 设为 `follows`。编辑器配置由它生成。
- `sops-nix`：flake 输入，负责 activation 阶段的 secret 解密。
- `clashix`：使用 fork `github:YorigamiChitose/clashix`，固定到 `529500d596fded5129639f60949167000bc51a41`；该 fork 增加 `secretFile`、`subscriptionUrlFile`、`tun.runtimeStateFile` 和 `tun.toggleService`。
- 桌面：Niri、kitty、waybar、fuzzel、mako、fcitx5 + rime-ice 均取自 26.11；Edge 使用 nixpkgs 的 `microsoft-edge`（unfree，`modules/common/base.nix` 按名字放行）；Clashix 用 `programs.clashix`，TUN 通过 Waybar 的 `custom/clashix` 切换。
- `steelix`：nixpkgs 的 `pkgs.steelix`（Helix `steel-event-system` 分支 + `steel,git`）。nixpkgs 的 steelix runtime 只含 grammars/queries，`home/common/nhx.nix` 另行拼一个带 themes 与 tutor 的 runtime 并重新包装 `hx`。
- `steel-pty`：nhx 标记为 unfree，`modules/common/base.nix` 按名字放行；Rust cdylib 无二进制缓存，首次 switch 需本地编译。
- `fastfetch`、`typst`：取自 26.11（分别 2.71.0 / 0.15.1）。
- `pi-coding-agent`：来自 `nixpkgs-unstable`，经 `pkgs.unstable` 取用。
- `go-musicfox`：在 `pkgs/latest/go-musicfox` 中自行维护，当前 5.4.0。
- `PrismLauncher`：取自 26.11，当前 12.0.0。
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

## 提交信息

提交信息使用 [Conventional Commits](https://www.conventionalcommits.org/)：

```text
<type>(<scope>): <summary>
```

常用 type：

- `feat`：新增功能
- `fix`：修复问题
- `refactor`：不改变行为的重构
- `docs`：文档
- `chore`：维护性改动
- `test`：测试
- `build` / `ci`：构建与流水线
- `perf`：性能优化

scope 使用受影响的主机、模块或包，例如 `desktop`、`clashix`、`packages`、`secrets`、`docs`。需要时在标题后空一行写正文。

## desktop

`desktop` 运行在 Acer Swift SF313-53（i5-1135G7 / Iris Xe / Intel AX201 / NVMe），系统层与用户层来自 `modules/desktop/`、`home/desktop/`、`home/hosts/desktop.nix`，使用 systemd-boot + greetd/tuigreet。

| 文件 | 内容 |
| --- | --- |
| `hosts/desktop/hardware-configuration.nix` | 真机分区（by-UUID）、initrd 模块、`kvm-intel` |
| `modules/hardware/desktop.nix` | 固件、Intel 微码、Iris Xe VA-API、`fstrim`、`thermald` |
| `home/hosts/desktop.nix` | niri 的 `output`：`eDP-1` 2256x1504@59.999，scale 1.5 |

`yori` 固定 `uid = 1000`，`test` 固定 `uid = 1001`（`modules/users/`）。

## 构建与切换

以下命令均在仓库根目录执行：

```bash
nix flake update                                  # 更新输入

sudo nixos-rebuild build --flake .#wsl            # 只构建，不激活
sudo nixos-rebuild switch --flake .#wsl           # 构建并激活
sudo nixos-rebuild switch --rollback              # 回滚到上一代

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

密钥缺失时 activation 无法解密 `neededForUsers` 的 secret；补齐密钥后重跑 switch。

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
4. 重新生成凭据并重建两个 sops 文件：
   - 密码哈希：`openssl passwd -6`，得到 `yori-password`、`test-password`。
   - SSH 密钥对：`ssh-keygen -t ed25519 -C "<注释>" -f ~/.ssh/id_ed25519`，取 `id_ed25519.pub` 内容作为 `id_ed25519.pub` 与 `authorized_keys` 两个键。
   - 明文写在 tmpfs（如 `$XDG_RUNTIME_DIR`），`sops -e` 加密到 `secrets/users/{users,ssh}.yaml`，随后删除明文。`ssh.yaml` 需要三个键：`id_ed25519`、`id_ed25519.pub`、`authorized_keys`。
5. 把新公钥加到 GitHub（SSH keys）以及其它服务器的 `authorized_keys`，并删除旧公钥。
6. clone 仓库到 `/home/yori/nixos-config`，`sudo nixos-rebuild switch --flake .#wsl`，验证登录与 `ssh -T git@github.com`。
7. 轮换外部凭据：GitHub token、NAS host key、其它 API token；这些值同样写入 `secrets/` 后再使用。
