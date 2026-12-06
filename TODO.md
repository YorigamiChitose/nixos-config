# TODO

## 下一步

### 部署 desktop / nas

- [ ] 在目标机执行 `nixos-generate-config`，把 `hardware-configuration.nix` 加进 `hosts/<host>/default.nix`，并按固件补 `boot.loader.*`
- [ ] 生成该机的系统 age 密钥，把公钥写进 `.sops.yaml` 的 `&<host>`
- [ ] 把 `&<host>` 加进 `secrets/users/ssh.yaml` 的接收者，执行 `sops updatekeys -y secrets/users/ssh.yaml`
- [ ] 启用 `.sops.yaml` 中 `secrets/hosts/<host>.yaml` 的 `creation_rule`，填内容后 `sops -e -i`
- [ ] 填充 `hosts/<host>/packages.nix` 与 `home/hosts/<host>.nix`

### 密钥维护

- [ ] 离线备份两把 age 私钥，分开存放（`README.md` 的「密码与密钥」有路径与权限）
- [ ] 备份 `git bundle`：`.sops.yaml` 与 `secrets/*.yaml` 只存在于 git
- [ ] 恢复演练：用备份密钥在临时 HOME 解密 `secrets/users/{users,ssh}.yaml`
- [ ] 撤销演练：从 `.sops.yaml` 移除某台机的公钥 → `sops updatekeys -y` → 确认解不开 → 恢复
- [ ] 改密码或换 SSH 密钥后，按 `README.md` 的流程更新 sops 文件并 switch

## 已知信息

- 系统 age 密钥在 `/var/lib/sops-nix/age-system-<host>.key`（`600 root:root`），用户 age 密钥在 `~/.config/sops/age/age-user-<user>-<host>.key`（`600`）；两者都在仓库之外，丢失只能按 README「没有 age 密钥」整份重建。
- `nas` 的 `authorized_keys` 来自 sops 解密结果，因此登录依赖 age 密钥可用；`nas` 有控制台兜底。
- 部署 `nas` 前必须把它的 age 公钥加进 `secrets/users/ssh.yaml`，否则该机解不开登录公钥。
- `flakePath` 固定为 `/home/yori/nixos-config`（`home/common/nhx.nix`，供 nixd 求值），仓库换位置需同步修改。
- `.envrc` 不接入，`rremu` 三个仓库手动 `nix develop`。
- 版本来源约定：上游开发版走 flake input + `packages.<system>`，nixpkgs-unstable 的包走 `pkgs.unstable`。
- `desktop` / `nas` 的硬件配置、bootloader、主机级 secret 内容都还是空的。