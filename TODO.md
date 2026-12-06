# TODO

本文件只列未完成的事项。已完成的部分（sops 迁移、仓库历史重写、git 配置、direnv、steelix/nhx、fastfetch 等）与日常操作流程见 `README.md`。

## 部署 desktop / nas

- [ ] 在目标机执行 `nixos-generate-config`，把 `hardware-configuration.nix` 加入 `hosts/<host>/default.nix` 的 imports，并按固件补充 `boot.loader.*`
- [ ] 生成该机的系统 age 密钥 `/var/lib/sops-nix/age-system-<host>.key`（`600 root:root`，仓库之外），公钥写入 `.sops.yaml` 的 `&<host>`
- [ ] 把 `&<host>` 加进 `secrets/users/ssh.yaml` 的 recipients，然后 `sops updatekeys -y secrets/users/ssh.yaml`
- [ ] 启用 `.sops.yaml` 中 `secrets/hosts/<host>.yaml` 的 creation_rule，填充内容后 `sops -e -i secrets/hosts/<host>.yaml`
- [ ] 填充 `hosts/<host>/packages.nix` 与 `home/hosts/<host>.nix`
- [ ] 部署后确认公钥登录：`ssh <user>@<host>`（nas 的 `authorized_keys` 来自 sops 解密结果）

## 密钥与备份

- [ ] 离线备份两把 age 私钥，且分开存放：`/var/lib/sops-nix/age-system-wsl.key`、`~/.config/sops/age/age-user-yori-wsl.key`
- [ ] 备份仓库快照（`git bundle`）：`.sops.yaml` 与 `secrets/*.yaml` 只存在于 git 中
- [ ] 恢复演练：用备份的 age 密钥在临时 HOME 解密 `secrets/users/users.yaml` 与 `secrets/users/ssh.yaml`
- [ ] 撤销演练：从 `.sops.yaml` 移除某台机的公钥 → `sops updatekeys -y` → 确认该机解不开 → 恢复公钥
- [ ] 改密码后重新生成密码哈希并更新 `secrets/users/users.yaml`，再 switch

## 已决定（不再重复讨论）

- 登录公钥与密码哈希统一由 sops 管理，配置中不留明文
- nas 具备控制台兜底，因此「登录公钥依赖 sops 解密」的风险接受
- `.envrc` 不接入；三个 rremu 仓库保持手动 `nix develop`
- 上游开发版软件走 flake input + `packages.<system>`，unstable 稳定包走 `pkgs.unstable`