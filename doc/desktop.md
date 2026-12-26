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

Niri 只负责窗口管理与布局；桌面壳层统一由 Noctalia 接管：
bar（工作区、窗口标题、CPU/内存、tray、网络、蓝牙、音量、亮度、电池、控制中心、会话）、
launcher、通知、锁屏、壁纸、OSD、剪贴板、空闲锁屏/关屏/挂起、截图与标注。
Noctalia 以 user systemd service 随 `graphical-session.target` 启动，主题固定为内置
Tokyo-Night，字体 Maple Mono NF CN；截图保存到 `~/Pictures/Screenshots`。

其余独立组件：

- kitty：终端，Tokyo Night 主题
- fcitx5 + rime-ice：雾凇拼音，主题 `monospace-dark`；当前输入法通过 tray 暴露给
  Noctalia 的 `keyboard_layout` widget 与 OSD
- Edge（`microsoft-edge`，unfree，按包名放行）

旧组件 waybar、mako、fuzzel、swaybg、swaylock、swayidle、grim/slurp/swappy、
pavucontrol、networkmanagerapplet、brightnessctl、playerctl 已全部移除，由 Noctalia
自带实现替代。亮度通过 Noctalia 直接写 sysfs backlight，udev 规则把设备交给 `video`
组，yori 已加入该组。

## Clashix

`programs.clashix` 运行声明式 Mihomo（`modules/desktop/clashix/default.nix`）：

- mixed `7890`、HTTP `7891`、SOCKS5 `7892`，控制器 `127.0.0.1:9090`
- Zashboard 面板 `http://127.0.0.1:8080`，只绑定本机
- 默认启动代理，TUN 默认关闭；TUN 状态在 `/run/clashix/tun-enabled`，重启后回到关闭
- Noctalia bar 的 Clashix 插件（`home/desktop/noctalia/plugins/clashix/`，源码数据独立成文件）：
  - 每 2 秒调用 `clashix-status`，显示 `PROXY` / `TUN` / `TUN?` / `OFF`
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
