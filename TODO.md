# TODO

## 当前阶段：desktop-vm

- [x] 定下桌面方案：Niri（Wayland）、VM 用 UEFI、fcitx5 + rime-ice、kitty、Edge
- [x] 拆出 `modules/desktop/` 与 `home/desktop/`，新增 `.#desktop-vm`
- [x] `.#desktop-vm` 能完成 `nix build`（含 Niri、Waybar、kitty、fcitx5、Edge）
- [x] 生成 `desktop` / `desktop-vm` 的 age 密钥，公钥写入 `.sops.yaml`，`users.yaml` / `ssh.yaml` 已 `sops updatekeys`
- [ ] 在 VM 内执行 `nixos-generate-config`，替换 `hosts/desktop-vm/hardware-configuration.nix`
- [ ] 把 `~/nixos-keys/desktop-vm/*.key` 安装到 VM 目标路径：
  - `/var/lib/sops-nix/age-system-desktop-vm.key`（`0600 root:root`）
  - `~/.config/sops/age/age-user-yori-desktop-vm.key`（`0600 yori`）
- [ ] VM 内首次 `sudo nixos-rebuild switch --flake .#desktop-vm`
- [ ] 验证 Niri 会话、fcitx5 + rime-ice、kitty、Edge、音频、网络
- [ ] 若 Niri 起不来：检查 VirtualBox 的 3D/VMSVGA、`ls /dev/dri`、`dmesg | grep -i drm`
- [ ] 调整 Niri 键位、Waybar 模块、kitty 字体、rime-ice 方案与候选词

## 桌面配置（已实现，待 VM 验证）

- [x] 输入法改用 rime-ice（雾凇拼音），只保留 `rime_ice` 方案，默认简体
- [x] fcitx5 主题 `monospace-dark`：Maple Mono NF CN、圆角、暗色
- [x] VM 分辨率 1920x1080；desktop 占位 2560x1440@120
- [x] Pi 只保留 DeepSeek 官方与阿里云 MaaS 四个模型，`auth.json` 入 sops
- [x] Pi 的 `models.json` / `settings.json` 由 Nix 管理，`settings.json` 以仓库优先 merge
- [ ] VM 内验证输入法默认简体、主题外观、1920x1080
- [ ] 真机 desktop 填 `niri msg outputs` 的实际 connector 和刷新率
- [ ] 轮换 DeepSeek / Aliyun API key（迁移前是明文）

## 后续：desktop 真机

- [ ] 目标机 `nixos-generate-config`，加入 `hosts/desktop/hardware-configuration.nix`
- [ ] 补 `boot.loader.*`（UEFI 通常 systemd-boot）
- [ ] `modules/hardware/desktop.nix` 补 GPU/固件/微码
- [x] 生成 `desktop` 的系统级与用户级 age 密钥，公钥写入 `.sops.yaml`
- [x] 把 `&desktop` 加进 `secrets/users/{users,ssh}.yaml` 的接收者，执行 `sops updatekeys -y`
- [x] 启用 `.sops.yaml` 中 `secrets/hosts/desktop.yaml` 的 `creation_rule`
- [ ] 把 `~/nixos-keys/desktop/*.key` 安装到真机目标路径
- [ ] 填充 `hosts/desktop/packages.nix`
- [ ] 真机验证后决定是否保留 `desktop-vm`

## 后续：nas

- [ ] 目标机 `nixos-generate-config`，加入 `hosts/nas/hardware-configuration.nix`
- [ ] 补 `boot.loader.*`
- [ ] 生成该机 age 密钥，加入 `.sops.yaml` 与 `secrets/users/ssh.yaml` 接收者
- [ ] 启用 `secrets/hosts/nas.yaml` 的规则
- [ ] 填充 `hosts/nas/packages.nix`

## 密钥维护

- [ ] 离线备份两把 WSL age 私钥，分开存放（`README.md` 的「密码与密钥」有路径与权限）
- [ ] 备份 `git bundle`：`.sops.yaml` 与 `secrets/*.yaml` 只存在于 git
- [ ] 恢复演练：用备份密钥在临时 HOME 解密 `secrets/users/{users,ssh}.yaml`
- [ ] 撤销演练：从 `.sops.yaml` 移除某台机的公钥 → `sops updatekeys -y` → 确认解不开 → 恢复
- [ ] 改密码或换 SSH 密钥后，按 `README.md` 的流程更新 sops 文件并 switch

## 已知信息

- 系统 age 密钥在 `/var/lib/sops-nix/age-system-<host>.key`（`600 root:root`），用户 age 密钥在 `~/.config/sops/age/age-user-<user>-<host>.key`（`600`）；两者都在仓库之外，丢失只能按 README「没有 age 密钥」整份重建。
- `desktop-vm` 的 sops 密钥文件名按 hostname 推导；首次 switch 前必须就位，否则 `neededForUsers` 无法解密，密码与 SSH 配置不会生效。
- Pi 的 API key 只存在 `secrets/users/pi.yaml`（接收者为各 host 的 yori 用户密钥）；`~/.pi/agent/models.json` 不含 key，`settings.json` 由仓库优先 merge，`modules.json` 已废弃并删除。
- `desktop` / `desktop-vm` 的 age 私钥暂存在 WSL 的 `~/nixos-keys/`（`700` 目录，`600` 文件），公钥已进 `.sops.yaml`；部署时复制到 README 表格中的目标路径。
- `desktop-vm` 与 `desktop` 共用 `modules/desktop/`、`home/desktop/`；VM 硬件差异只在 `modules/hardware/desktop-vm.nix` 与 `hosts/desktop-vm/`。
- `hosts/desktop-vm/hardware-configuration.nix` 目前是按 VirtualBox + UEFI + SATA 写的占位，磁盘 UUID/分区号以 VM 内生成结果为准。
- `microsoft-edge` 是 unfree，`modules/common/base.nix` 的 `allowUnfreePredicate` 按名字放行。
- `nas` 的 `authorized_keys` 来自 sops 解密结果，因此登录依赖 age 密钥可用；`nas` 有控制台兜底。
- 部署 `nas` 前必须把它的 age 公钥加进 `secrets/users/ssh.yaml`，否则该机解不开登录公钥。
- `flakePath` 固定为 `/home/yori/nixos-config`（`home/common/nhx.nix`，供 nixd 求值），仓库换位置需同步修改。
- `.envrc` 不接入，`rremu` 三个仓库手动 `nix develop`。
- 版本来源约定：上游开发版走 flake input + `packages.<system>`，26.11 里没有的包才走 `pkgs.unstable`。
- `desktop` 的硬件配置、bootloader、主机级 secret 内容仍然为空。