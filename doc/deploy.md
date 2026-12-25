# 部署与升级

## 构建与切换

命令均在仓库根目录执行：

```bash
nix flake update                                  # 更新全部 inputs

sudo nixos-rebuild build --flake .#wsl            # 只构建，不激活
sudo nixos-rebuild switch --flake .#wsl           # 构建并激活
sudo nixos-rebuild switch --rollback              # 回滚到上一代

sudo nixos-rebuild build --flake .#desktop        # desktop / nas 用法相同
```

## 版本

| 来源 | 版本 / 说明 |
| --- | --- |
| `nixpkgs` | `nixos-26.11` |
| `home-manager` | `release-26.11` |
| `nixos-wsl` | `release-26.11` |
| `nhx` | flake 输入，URL 锁定在具体 rev，`nixpkgs` 用 `follows` |
| `sops-nix` | flake 输入，负责 activation 阶段解密 secret |
| `clashix` | fork `github:YorigamiChitose/clashix`，固定 rev；该 fork 增加 `secretFile`、`subscriptionUrlFile`、`tun.runtimeStateFile`、`tun.toggleService` |

只升级 unstable 包：

```bash
nix flake update nixpkgs-unstable
```

升级 `nhx`：先改 `flake.nix` 里的 rev，再 `nix flake update nhx`。

`system.stateVersion` 与 `home.stateVersion` 固定为安装时的版本（`26.05`），用于数据迁移，
不随 nixpkgs 升级变动。

## 重装与迁移

### 保留 age 密钥（常规重装、迁移）

前提：两把 age 私钥的离线备份 + 本仓库。

1. 安装系统并保持联网（WSL 用 NixOS-WSL 安装器，物理机用 live ISO）。
2. **第一次 `nixos-rebuild switch` 之前**把密钥恢复到原位：

   ```bash
   sudo install -Dm600 -o root -g root age-system-wsl.key /var/lib/sops-nix/age-system-wsl.key
   install -Dm600 age-user-yori-wsl.key ~/.config/sops/age/age-user-yori-wsl.key
   ```

3. 把仓库 clone 到 `~/nixos-config`（`flakePath` 指向这里，换路径要改
   `home/common/nhx.nix` 的默认值或对应 host 的覆盖值）。
4. `sudo nixos-rebuild switch --flake .#wsl`。
5. 验证：`sudo -k && sudo true`（sops 解出的密码哈希生效）、`ls -l ~/.ssh/id_ed25519`、
   `ssh -T git@github.com`。

密钥缺失时 activation 无法解密 `neededForUsers` 的 secret，补齐后重跑 switch。

### 没有 age 密钥（重新生成全部凭据）

除了重装系统，还要重新生成 age 密钥、SSH 密钥对与密码哈希，并轮换外部凭据。

1. 在任意可运行 nix 的环境准备工具：`nix shell nixpkgs#sops nixpkgs#age nixpkgs#openssh`。
2. 生成两把新的 age 密钥并放到目标路径，记录公钥：

   ```bash
   sudo mkdir -p /var/lib/sops-nix
   sudo age-keygen -o /var/lib/sops-nix/age-system-wsl.key
   sudo chmod 600 /var/lib/sops-nix/age-system-wsl.key
   age-keygen -o ~/.config/sops/age/age-user-yori-wsl.key
   age-keygen -y /var/lib/sops-nix/age-system-wsl.key
   age-keygen -y ~/.config/sops/age/age-user-yori-wsl.key
   ```

3. 用新公钥替换 `.sops.yaml` 里的 `&wsl` 与 `&yori`。
4. 重新生成凭据并重建 sops 文件：
   - 密码哈希：`openssl passwd -6`，得到 `yori-password`、`test-password`。
   - SSH 密钥对：`ssh-keygen -t ed25519 -C "<注释>" -f ~/.ssh/id_ed25519`；公钥内容同时作为
     `id_ed25519.pub` 与 `authorized_keys` 两个键。
   - 明文只写在 tmpfs（如 `$XDG_RUNTIME_DIR`），`sops -e` 加密到
     `secrets/users/{users,ssh}.yaml` 后删除。`ssh.yaml` 需要三个键：`id_ed25519`、
     `id_ed25519.pub`、`authorized_keys`。
5. 把新公钥加到 GitHub 和其它服务器的 `authorized_keys`，删除旧公钥。
6. clone 仓库到 `~/nixos-config`，`sudo nixos-rebuild switch --flake .#wsl`，验证登录与
   `ssh -T git@github.com`。
7. 轮换外部凭据：GitHub token、NAS host key、其它 API token，写入 `secrets/` 后再使用。
