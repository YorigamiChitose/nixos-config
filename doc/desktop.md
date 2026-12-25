# desktop

Acer Swift SF313-53：i5-1135G7（Tiger Lake / Iris Xe）、Intel AX201 无线、NVMe 系统盘。
systemd-boot + greetd/tuigreet 登录，niri（Wayland）桌面。

| 文件 | 内容 |
| --- | --- |
| `hosts/desktop/hardware-configuration.nix` | 分区（by-UUID）、initrd 模块、`kvm-intel` |
| `modules/hardware/desktop.nix` | 固件、Intel 微码、Iris Xe VA-API、`fstrim`、`thermald`、开机清 NumLock |
| `home/hosts/desktop.nix` | niri 输出：`eDP-1` 2256x1504@59.999，scale 1.5 |
| `home/desktop/niri.nix` | niri 配置；键位表见 [niri-keybindings.md](niri-keybindings.md) |

## 小键盘模式

该机型的内置键盘把数字键叠加在 `U`/`I`/`O`/`J`/`K`/`L` 上，`Fn+F12` 切换，是否生效取决于
NumLock 标志。因此：

- `home/desktop/niri.nix` 不写 `input.keyboard.numlock`（niri 启动时会把 NumLock 打开）；
- `modules/hardware/desktop.nix` 的 `numlock-off` 服务开机对所有 VT 执行 `setleds -D -num`。

## 桌面组件

Niri + greetd/tuigreet；kitty（终端）、waybar（状态栏）、fuzzel（启动器）、mako（通知）、
swaybg/swaylock（壁纸、锁屏）；fcitx5 + rime-ice（雾凇拼音，默认简体，主题 `monospace-dark`，
字体 Maple Mono NF CN）；Edge（`microsoft-edge`，unfree，按包名放行）。

## Clashix

`programs.clashix` 运行声明式 Mihomo（`modules/desktop/clashix/default.nix`）：

- mixed `7890`、HTTP `7891`、SOCKS5 `7892`，控制器 `127.0.0.1:9090`
- Zashboard 面板 `http://127.0.0.1:8080`，只绑定本机
- 默认启动代理，TUN 默认关闭；TUN 状态在 `/run/clashix/tun-enabled`，重启后回到关闭
- Waybar 的 `custom/clashix` 显示 `PROXY` / `TUN` / `OFF`
  - 左键：切换 TUN；右键：打开面板（自动带控制器 secret）；中键：重启 Clashix
- 切换 TUN 后已打开的 Edge 需要完全退出再重开

订阅 URL 与控制器 secret 在 `secrets/users/clashix.yaml`，解密到 `/run/secrets/clashix/`。
`clashix-update.timer` 每天按 sops 里的 URL 拉取订阅，成功后自动重启 `clashix.service`，
TUN 状态保持不变。

手动刷新订阅：

```bash
sudo systemctl start clashix-update
journalctl -u clashix-update -b -n 20 --no-pager
```
