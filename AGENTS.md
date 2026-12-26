# AGENTS

在本仓库修改配置时的约定。提交前请先读这一份。

## 分层

| 位置 | 放什么 |
| --- | --- |
| `flake.nix` | 只声明 inputs、`mkHost`、formatter，不写具体配置 |
| `hosts/<host>/default.nix` | 主机唯一入口：导入模块、设置主机名、组装该机的 Home Manager 用户 |
| `modules/hardware/<host>.nix` | 该机的硬件或运行环境差异（GPU、固件、WSL、SSH 服务等） |
| `modules/common/` | 所有主机共享的系统级配置 |
| `modules/desktop/` | 桌面产品层（系统级） |
| `modules/users/` | 账号、组、登录 shell；密码哈希与公钥来自 sops |
| `home/common/` | 所有用户共享的 Home Manager 配置 |
| `home/hosts/<host>.nix` | 主机相关的用户级配置（当前只有 `desktop.nix`） |
| `home/users/<user>/` | 用户私有配置 |
| `home/desktop/` | 桌面产品层（用户级） |

硬性规则：

1. host 之间不互相 import；需要共享就下沉到 `modules/common/` 或 `home/common/`。
2. host 入口不堆大段软件列表。
3. 真机硬件差异留在 `modules/hardware/<host>.nix`，桌面产品层放 `modules/desktop/`、`home/desktop/`。
4. 外部 flake 的 Home Manager 模块（`nhx`、`sops-nix`）通过 `modules/common/home-manager.nix` 的 `home-manager.sharedModules` 引入。
5. `secrets/` 只放 sops 加密后的 yaml。配置里不出现明文私钥、公钥、密码哈希、API key，只引用解密后的运行时路径。
6. 大块数据放成真实文件，`.nix` 只做接线：fish 函数与配色用 `fish/*.fish`，Steel 键位用 `helix/steel-extra.scm`，输入法主题用 `fcitx5/theme.nix`，通过 `builtins.readFile` 引入；桌面壳层配置集中在 `home/desktop/noctalia.nix`，Noctalia 本地插件放 `home/desktop/noctalia/plugins/`。

## 软件包归属

| 软件类型 | 位置 |
| --- | --- |
| 所有主机、所有用户都要的系统工具 | `modules/common/packages.nix` |
| 桌面产品层（DE、输入法、桌面系统工具） | `modules/desktop/` |
| 桌面用户级配置（Noctalia、niri、kitty、fcitx5、Edge） | `home/desktop/` |
| 仅某类硬件需要的系统软件 | `hosts/<host>/`（需要时新建文件并加入 imports） |
| 所有用户都要的开发工具和用户工具 | `home/common/packages.nix`、`home/common/development.nix` |
| 仅某个用户需要的软件 | `home/users/<user>/packages.nix`（需要时新建） |
| 仅某类硬件需要的用户配置 | `home/hosts/<host>.nix` |

不要留空的占位模块：不需要时就不建文件，需要时再新建并加入 `imports`。
| nixpkgs-unstable 提供的包 | `pkgs.unstable.<name>` |
| 仓库内自行维护的包 | `pkgs/latest/<name>` |

overlay 只允许新增属性名（如 `unstable`），不要覆盖 nixpkgs 已有属性名。

## 验证

```bash
nix fmt -- --ci                                            # nixfmt 检查
nix build --dry-run --no-link .#nixosConfigurations.desktop.config.system.build.toplevel
nix eval .#nixosConfigurations.desktop.config.<option>     # 抽查求值结果
```

只改注释或只做重构时，用 `nix eval --raw .#nixosConfigurations.<host>.config.system.build.toplevel.drvPath`
对比改动前后的 drv 路径：一致即说明生成的系统没有变化。

## 提交信息

提交信息必须用**英文**，并遵循 [Conventional Commits](https://www.conventionalcommits.org/)：

```text
<type>(<scope>): <summary>
```

- type 用 `feat`、`fix`、`refactor`、`docs`、`chore`、`test`、`build`、`ci`、`perf`。
- scope 取受影响的主机、模块或包，如 `desktop`、`clashix`、`packages`、`secrets`、`docs`。
- summary 用小写、不带句尾句点；需要正文时空一行再写，同样用英文。
- 提交信息里不出现中文或其它非英文内容，引用配置项/路径时保持原样。

## 提示

- 仓库路径约定为 `~/nixos-config`。`NIXOS_CONFIG` 环境变量指向它（由
  `home/users/yori/default.nix` 从主目录推导）。
- `home/common/nhx.nix` 的 `my.editor.flakePath` 供 nixd 求值本 flake，默认
  `/home/yori/nixos-config`；仓库换位置时由 host 覆盖该 option。
