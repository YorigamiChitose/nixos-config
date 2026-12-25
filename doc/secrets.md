# 密码与密钥

所有 secret 由 sops + age 管理，加密文件在 `secrets/`，私钥在本机文件系统上（不在仓库内），
两把 age 私钥都必须离线备份。

## age 密钥

| 级别 | 路径 | 权限 | 用途 |
| --- | --- | --- | --- |
| 系统级 | `/var/lib/sops-nix/age-system-<host>.key` | `0600 root:root` | 解密密码哈希与 `authorized_keys`；`neededForUsers` 在创建用户前读取 |
| 用户级 | `~/.config/sops/age/age-user-<user>-<host>.key` | `0600 <user>` | Home Manager 以用户身份解密登录密钥对 |

路径中的主机名来自 `config.networking.hostName`（`modules/common/sops.nix`）。

## sops 文件

| 文件 | 键 | 解密后位置 | 消费方 |
| --- | --- | --- | --- |
| `secrets/users/users.yaml` | `yori-password`、`test-password` | `/run/secrets-for-users/<name>`（0400） | `hashedPasswordFile` |
| `secrets/users/ssh.yaml` | `id_ed25519`、`id_ed25519.pub` | `~/.ssh/id_ed25519`（0600）、`~/.ssh/id_ed25519.pub`（0644） | ssh / git |
| `secrets/users/ssh.yaml` | `authorized_keys` | `/run/secrets/ssh/authorized_keys-yori`（0400） | `services.openssh.authorizedKeysFiles`（nas） |
| `secrets/users/pi.yaml` | `auth.json` | `~/.pi/agent/auth.json`（0600） | pi 的 DeepSeek / 阿里云 MaaS API key |
| `secrets/users/clashix.yaml` | `subscription-url`、`controller-secret` | `/run/secrets/clashix/`（0400） | Clashix 订阅更新与控制器鉴权 |

接收者由 `.sops.yaml` 的 `creation_rules` 按路径决定（第一条命中生效）。`secrets/hosts/<host>.yaml`
是主机专属 secret，只有该主机能解。`modules/common/sops.nix` 开启了
`sops.validateSopsFiles`，构建时会校验接收者，避免提交后才发现某台机器解不开。

私钥目标位置：

| 主机 | 系统级 | 用户级 |
| --- | --- | --- |
| `desktop` | `/var/lib/sops-nix/age-system-desktop.key` | `~/.config/sops/age/age-user-yori-desktop.key` |

## 日常操作

```bash
# 系统级 secret（root 密钥，必须显式指定）
sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-wsl.key \
  sops -d secrets/users/users.yaml
sudo SOPS_AGE_KEY_FILE=/var/lib/sops-nix/age-system-wsl.key \
  EDITOR="$(command -v hx)" sops secrets/users/users.yaml

# 用户级 secret（fish 已导出 SOPS_AGE_KEY_FILE，无需额外参数）
sops secrets/users/ssh.yaml
```

- 新增 secret：在 `secrets/` 下建文件（接收者由 `path_regex` 决定），`sops -e -i` 加密，
  再在 `modules/common/sops.nix` 或 Home Manager 侧声明 `sops.secrets.<name>`。
- 改密码：`openssl passwd -6` 生成新哈希，按上面的方式编辑 `secrets/users/users.yaml`，再 switch。
- 换 SSH 密钥：`ssh-keygen` 生成新密钥对，更新 `ssh.yaml` 的三个键，并把新公钥加到
  GitHub / 服务器。
- 改接收者（加机器、轮换密钥）：改 `.sops.yaml` 后执行 `sops updatekeys -y <file>`。
- `authorized_keys` 依赖 sops 解密，链路失败时无法用公钥登录；`nas` 需要控制台兜底。
- 部署 `nas` 前要把它的 age 公钥加进 `.sops.yaml` 与 `secrets/users/ssh.yaml` 的接收者。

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

| 路径 | 期望 |
| --- | --- |
| `/home` | `root:root 755`（不能归 `yori`，否则可操作其他用户家目录） |
| `/home/yori` | `yori:users 700` |
| `~/.config`、`~/.local` | `yori:users`，可写 |
| `~/.cache`、`~/.ssh` | `700` |
| `~/.config/sops/age` | `700`，其中 `*.key` 为 `600` |
| `/var/lib/sops-nix` | `root:root 700`，其中 `age-system-desktop.key` 为 `600` |
| `~/.pi/agent` | `700`，其中 `auth.json` 为 `600` |

家目录里除了指向 `/nix/store` 的符号链接外，不应出现 root 拥有的文件。

```bash
sudo chown root:root /home
sudo chmod 755 /home
sudo chmod 700 /var/lib/sops-nix
chmod 700 ~/.ssh
```
