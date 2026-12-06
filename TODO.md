# TODO

## 密钥迁移到 sops-nix + age

目标：仓库中不再出现任何明文 secret；每台主机一把独立的 age 密钥；secret 按「主机 / 用途」分文件，一台机器只能解开属于自己的那份。

范围：

| 内容 | 是否纳入 | 说明 |
| --- | --- | --- |
| 用户密码哈希（现 `secrets/*.passwd`） | 是 | 已在 git 中明文，且需在创建用户前可用 |
| GitHub / API token、部署凭据 | 是 | 机器需要非交互读取 |
| NAS host key | 是 | 服务端凭据 |
| 登录用 SSH 私钥 | 是（见 P3） | HM 侧解密到 `~/.ssh/id_ed25519`；授权只给需要的机器 |
| age 私钥本身 | 否 | 必须放在仓库之外，且离线备份 |

### 设计

| secret | 存放文件 | 解密后路径 | 权限 | 消费方 |
| --- | --- | --- | --- | --- |
| 用户密码哈希 | `secrets/users/users.yaml` | `/run/secrets-for-users/<user>-password` | `0400` | `users.users.<user>.hashedPasswordFile` |
| wsl 专属 token | `secrets/hosts/wsl.yaml` | `/run/secrets/hosts/wsl/<name>` | `0400` | 需要的 systemd unit / HM 程序 |
| desktop / nas 专属 | `secrets/hosts/<host>.yaml` | 同上 | `0400` | 部署那两台时再落地 |
| NAS host key | `secrets/hosts/nas.yaml` | `/run/secrets/hosts/nas/host_key` | `0400` | 部署脚本 |
| SSH 登录私钥 | `secrets/users/ssh.yaml` | `~/.ssh/id_ed25519` | `0600` | ssh 客户端（HM 侧解密） |

`.sops.yaml`（`path_regex` 决定谁能解开；改完必须 `sops updatekeys -y` 重新加密）：

```yaml
keys:
  - &wsl     age1... # wsl 的公钥
  - &desktop age1...
  - &nas     age1...

creation_rules:
  - path_regex: ^secrets/hosts/wsl\.yaml$
    key_groups: [{ age: [*wsl] }]
  - path_regex: ^secrets/hosts/desktop\.yaml$
    key_groups: [{ age: [*desktop] }]
  - path_regex: ^secrets/hosts/nas\.yaml$
    key_groups: [{ age: [*nas] }]
  # 跨机共用的用户凭据：三台都能解
  - path_regex: ^secrets/users/.*\.yaml$
    key_groups: [{ age: [*wsl, *desktop, *nas] }]
```

已定决策：

- 系统侧 age 密钥固定放 `/var/lib/sops-nix/age-system-<host>.key`（`600 root:root`），因为 `neededForUsers` 在建用户前执行，读不到 HOME 下的密钥
- `sops` 与 `age` CLI 已加入 `home/common/development.nix`
- P3（SSH 私钥纳入 sops）纳入执行范围

目录与 `.gitignore`：

```text
.sops.yaml
secrets/
├── hosts/wsl.yaml
├── hosts/desktop.yaml
├── hosts/nas.yaml
└── users/users.yaml
```

```gitignore
!.sops.yaml
!secrets/
!secrets/**/*.yaml
```

前置条件：

- [x] `sops` 与 `age` CLI 在 PATH 上（已加入 `home/common/development.nix`）

### P0 接入 sops-nix（不迁移任何 secret）

- [x] `flake.nix` 增加 `sops-nix` input，`inputs.nixpkgs.follows = "nixpkgs"`
- [x] 新增 `modules/common/sops.nix`：import `inputs.sops-nix.nixosModules.sops`，只设 `sops.age.keyFile` 与 `sops.validateSopsFiles = true`，不定义任何 secret
- [x] `modules/common/default.nix` 导入 `./sops.nix`
- [x] `.gitignore` 放行 `.sops.yaml` 与 `secrets/**/*.yaml`
- [x] 在 wsl 以 root 生成 age 密钥：
      `sudo mkdir -p /var/lib/sops-nix`
      `sudo age-keygen -o /var/lib/sops-nix/age-system-wsl.key`
      `sudo chmod 600 /var/lib/sops-nix/age-system-wsl.key && sudo chown root:root /var/lib/sops-nix/age-system-wsl.key`
      再把输出的 `age1...` 公钥写入 `.sops.yaml`

验收：

- `nix flake lock` 成功；`sudo nixos-rebuild build --flake .#wsl` 通过
- switch 后 `journalctl -b | grep -i sops` 无 `error`
- `ls /run/secrets /run/secrets-for-users` 均为空（尚未定义 secret）
- 仓库内 `git status` 干净，age 私钥不出现在任何被跟踪文件中

回滚：删除 input 与 `./sops.nix` 的 import，`sudo nixos-rebuild switch --rollback`。

### P1 迁移用户密码哈希

- [x] 用 `sops secrets/users/users.yaml` 创建加密文件，内容为两个用户的哈希（键名 `yori-password` / `test-password`）
- [x] `sops.secrets."<user>-password"`：`neededForUsers = true`、`mode = "0400"`
- [x] `modules/users/yori.nix`、`modules/users/test.nix` 的 `hashedPasswordFile` 改为 `config.sops.secrets."<user>-password".path`
- [x] 同一提交内 `git rm secrets/*.passwd`

验收：

- switch 后 `/run/secrets-for-users/yori-password`、`/run/secrets-for-users/test-password` 存在且权限 `0400`
- 内容与迁移前一致：`sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-wsl.key sops -d secrets/users/users.yaml` 的输出与旧 `*.passwd` 相同
- `sudo -k && sudo true` 用原密码可通过；`su - test` 可用原密码登录
- 仓库中不再有明文哈希：`git ls-files secrets/` 只剩 `.yaml`；`git grep -n '\$6\$' -- . ':!TODO.md'` 为空
- `/nix/store` 中不出现哈希：`sudo grep -rl "$(sudo head -c 20 /run/secrets-for-users/yori-password)" /nix/store 2>/dev/null` 为空

回滚：把 `hashedPasswordFile` 改回 `secrets/*.passwd` 路径并从 git 恢复文件，switch。

### P2 主机专属 secret

- [ ] wsl：把需要的 token 写入 `secrets/hosts/wsl.yaml`，配置对应 `sops.secrets.<name>`
- [ ] 消费方改为读取解密后的运行时路径（不要 `builtins.readFile`，不要 `home.file`）
- [x] desktop / nas 先写占位文件：`secrets/hosts/{desktop,nas}.yaml` 只有注释与操作步骤，`.sops.yaml` 里的规则暂时注释掉
- [ ] desktop / nas 部署时：生成各自 age 密钥、公钥写入 `.sops.yaml`、启用规则、填充后 `sops -e -i`、再 `sops updatekeys -y`

验收：

- 每台机只能解开自己的 `secrets/hosts/<host>.yaml`（在另一台机上 `sops -d` 应失败）
- 解密文件 `stat -c '%a %U:%G'` 符合表中的 `0400` / 期望所有者
- `nix-store -qR /run/current-system | grep -c secrets` 为 0

### P3 SSH 私钥纳入 sops

- [x] 生成用户级 age 密钥 `~/.config/sops/age/age-user-<user>-<host>.key`（与 root-only 的系统密钥分开）
- [x] `.sops.yaml` 增加用户级公钥，并为 `secrets/users/ssh.yaml` 配置 recipients `[wsl, yori]`（特例规则写在通用规则之前）
- [x] `inputs.sops-nix.homeManagerModules.sops` 加入 `modules/common/home-manager.nix` 的 `sharedModules`
- [x] 新增 `home/users/yori/ssh.nix`：`sops.age.keyFile` 指向用户密钥，`sops.secrets."ssh/id_ed25519"` → `~/.ssh/id_ed25519`、`0600`
- [x] 迁移前先移走手动私钥，避免与 activation 写入冲突
- [x] 创建并加密 `secrets/users/ssh.yaml`（键 `id_ed25519`）
- [x] 公钥同样纳入 sops（键 `id_ed25519.pub`），部署后写到 `~/.ssh/id_ed25519.pub`（0644）
- [x] 登录公钥不再出现在 Nix 配置中：`authorized_keys` 键解密到 `/run/secrets/ssh/authorized_keys-yori`，由 `services.openssh.authorizedKeysFiles` 读取
- [ ] 部署 nas 时把 nas 的 age 公钥加进 `secrets/users/ssh.yaml` 的 recipients，否则该机无法解密登录公钥（已确认 nas 有控制台兜底，锁死风险接受）

验收：

- 重新登录后 `ssh -T git@github.com` 免密码成功，私钥权限 `0600`
- `~/.ssh/id_ed25519` 不是 nix store 符号链接：`readlink -f` 指向 `/run/user/<uid>/secrets.d/<generation>/ssh/id_ed25519`
- 撤销演练：从 `.sops.yaml` 移除某台机公钥 → `sops updatekeys -y` → 该机解不开；同时其 `authorized_keys` 已移除

### P4 清理 git 历史（谨慎，可跳过）

- [ ] 用 `git filter-repo --path secrets/yori.passwd --path secrets/test.passwd --invert-paths` 重写历史
- [ ] force push，并在所有 clone 上重拉
- [ ] 先完成凭据撤销（改密码、吊销 token、清 `authorized_keys`），再重写历史

验收：

- `git log --all --oneline -- secrets/*.passwd` 为空
- `git log --all -p -S '$6$'` 无命中

### 注意点（踩坑清单）

1. `neededForUsers` 只能用于密码类 secret，解密到 `/run/secrets-for-users/`；权限必写 `0400`，不要手写 owner。
2. secret 的落点只能是 `/run`、`/run/user` 或 home；任何 `home.file` / `builtins.readFile` / `fetchurl` 都会把明文带进 nix store。
3. 改 `.sops.yaml` 后**必须** `sops updatekeys -y`，否则新机器解不开，且报错信息不直观。
4. 新增 secret 文件后先在目标机 `sops -d` 验证再提交；`path_regex` 写错会静默共享给错误的机器。
5. WSL 的 `/run` 是 tmpfs，重启后由 activation 重新解密；`wsl --shutdown` 后需确认 `home-manager-yori.service` 里的用户级 secret 也被重新生成。
6. **两把密钥、两个信任域**：系统侧 secret（密码哈希等）用 `/var/lib/sops-nix/age-system-<host>.key`（`600 root:root`，`neededForUsers` 在创建用户前就要可读）；用户级 secret（SSH 私钥）用 `~/.config/sops/age/age-user-<user>-<host>.key`，由 Home Manager 以用户身份解密。不要用同一把钥匙跨两个场景。
7. `users.mutableUsers` 默认 `true`，`passwd` 改的密码写 `/etc/shadow`、不会回写 sops；想要「配置即真相」需设 `false`，但改错会锁死自己。
8. 备份必须演练：删一份 secret → 从 git 恢复 → 确认可解密；再用离线备份的 age key 在临时 HOME 下解一次。
9. 撤销顺序：先吊销上游凭据（改密码、废 token、删 `authorized_keys`），再 rekey、最后才清 git 历史。
10. 同一仓库只用一种加密机制（sops），不要与 `git-crypt` 或手写 `age -e` 脚本混用。
11. `sops` 编辑时明文落在 `$TMPDIR`，确认它是 tmpfs；不要在工作目录留下临时明文。
12. **`sops` CLI 不读 nix 配置**：手工解密/编辑要显式指定密钥，例如
    `sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-wsl.key sops -d secrets/users/users.yaml`；
    编辑用 `sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-wsl.key EDITOR="$(command -v hx)" sops secrets/users/users.yaml`。
13. 密钥改名后 `sops` CLI 不再能找到默认路径，因此 `home/users/yori/ssh.nix` 里导出了 `SOPS_AGE_KEY_FILE`；以 root 操作的命令仍需显式传 `sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-<host>.key`。
14. `~/.ssh/id_ed25519` 是 sops-nix 维护的符号链接（`~/.config/sops-nix/secrets/...` → `/run/user/<uid>/secrets.d/<generation>/...`），重启后由 Home Manager activation 重建；确认 ssh 可用后再删除备份的 `~/.ssh/id_ed25519.manual`。
14. `desktop` / `nas` 是骨架机：P0/P1 先在 wsl 完成，那两台等部署时补公钥与 switch 验证。

### 通用验收（全部完成后）

- [ ] 仓库内不存在明文 secret：`git grep -nE '\$6\$|BEGIN OPENSSH PRIVATE KEY|ghp_'` 为空
- [ ] age 私钥不在仓库、不在 nix store，且有 2 份离线备份
- [ ] 每台主机只能解开自己的 secret 文件
- [ ] 恢复演练通过（离线 age key + git 中的加密文件）
- [ ] README 的「密码与密钥」与「版本策略」章节已更新为当前状态

## 开发环境

- [x] 启用 `direnv` + `nix-direnv`，接入 fish
- [x] 项目使用 `.envrc`：暂不接入（rremu 三个仓库保持手动 `nix develop`），此条按当前决定关闭

## 安全要求

- [x] 仓库中不再出现明文密码哈希、私钥、公钥或 Token（验收：`git grep -nE '\$6\$|BEGIN OPENSSH PRIVATE KEY|ssh-ed25519 AAAA|ghp_' -- . ':!TODO.md'` 为空）
- [x] 配置中不出现硬编码绝对路径（例外：`home/common/nhx.nix` 的 `flakePath`，已在 README 中说明）
- [x] 解密密钥不与仓库保存在同一信任域（`/var/lib/sops-nix/age-system-<host>.key` 与 `~/.config/sops/age/age-user-<user>-<host>.key` 均在仓库外）
- [ ] 主机丢失或泄露时可单独撤销并重新加密（待跑一次撤销演练：移除公钥 → `sops updatekeys -y` → 确认该机解不开）
- [x] 部署前审查配置变更，防止恶意 activation 代码（流程约定：`sops`、`system.activationScripts`、`home.activation` 相关改动需人工 review）