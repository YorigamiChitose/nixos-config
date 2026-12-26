# Niri 快捷键

`desktop` 的 niri 配置在 `home/desktop/niri.nix`，通过 Home Manager 的
`wayland.windowManager.niri` 生成 `~/.config/niri/config.kdl`。

**`enableDefaultConfig = false`**：niri 自带的默认绑定全部关闭，下面这份表就是可用的全部
键位，没有"默认还留着一些"的隐藏项。

- `Mod` = `Super`（Win 键）
- 表中未标 `allow-when-locked` 的绑定在锁屏时无效
- 运行 `Mod+Shift+/`（即 `Mod+Shift+Slash`）随时调出可视化快捷键面板

## 启动与退出

| 快捷键 | 动作 | 说明 |
| --- | --- | --- |
| `Mod+Return` | `spawn kitty` | 终端 |
| `Mod+D` | `noctalia msg panel-toggle launcher` | 应用启动器 |
| `Mod+S` | `noctalia msg panel-toggle control-center` | 控制中心（Noctalia） |
| `Mod+V` | `noctalia msg panel-toggle clipboard` | 剪贴板历史 |
| `Mod+Shift+Comma` | `noctalia msg settings-toggle` | Noctalia 设置窗口 |
| `Alt+Tab` / `Alt+Shift+Tab` | `noctalia msg window-switcher hold [reverse]` | 窗口切换器 |
| `Mod+Q` | `close-window` | 关闭当前窗口 |
| `Mod+Shift+E` | `quit` | 退出 niri 会话（登出回 greetd/tuigreet） |
| `Super+Alt+L` | `noctalia msg session lock` | 锁屏（Noctalia） |
| `Mod+Shift+P` | `power-off-monitors` | 关闭显示器（动鼠标/按键恢复） |
| `Mod+O` | `toggle-overview` | 总览（所有工作区/窗口缩略图），再次按下退出 |
| `Mod+Shift+/` | `show-hotkey-overlay` | 快捷键面板 |

## 焦点（不移动窗口）

| 快捷键 | 动作 |
| --- | --- |
| `Mod+Left` / `Mod+H` | `focus-column-left` |
| `Mod+Right` / `Mod+L` | `focus-column-right` |
| `Mod+Up` / `Mod+K` | `focus-window-up` |
| `Mod+Down` / `Mod+J` | `focus-window-down` |

`Left/Right` 按**列**移动，`Up/Down` 在**同一列内**的窗口之间移动。

## 移动窗口 / 列

| 快捷键 | 动作 |
| --- | --- |
| `Mod+Ctrl+Left` / `Mod+Ctrl+H` | `move-column-left` |
| `Mod+Ctrl+Right` / `Mod+Ctrl+L` | `move-column-right` |
| `Mod+Ctrl+Up` / `Mod+Ctrl+K` | `move-window-up` |
| `Mod+Ctrl+Down` / `Mod+Ctrl+J` | `move-window-down` |

## 工作区

niri 的工作区是动态的：切到空工作区会新建，清空后自动回收。

| 快捷键 | 动作 |
| --- | --- |
| `Mod+1` … `Mod+9` | `focus-workspace 1..9` |
| `Mod+Ctrl+1` … `Mod+Ctrl+9` | `move-column-to-workspace 1..9` |
| `Mod+Page_Down` | `focus-workspace-down` |
| `Mod+Page_Up` | `focus-workspace-up` |
| `Mod+Shift+Page_Down` | `move-workspace-down` |
| `Mod+Shift+Page_Up` | `move-workspace-up` |

注意 `move-workspace-*` 移动的是**整个工作区**（含其中所有窗口），不是当前窗口。

## 列宽与布局

预设列宽：`1/3`、`1/2`、`2/3`；新列默认 `1/2`。

| 快捷键 | 动作 | 说明 |
| --- | --- | --- |
| `Mod+R` | `switch-preset-column-width` | 在预设宽度间循环 |
| `Mod+Shift+R` | `switch-preset-column-width-back` | 反向循环 |
| `Mod+F` | `maximize-column` | 当前列占满可用宽度 |
| `Mod+Shift+F` | `fullscreen-window` | 真全屏（覆盖 Noctalia bar） |
| `Mod+C` | `center-column` | 列居中 |
| `Mod+Minus` | `set-column-width "-10%"` | 收窄 10% |
| `Mod+Equal` | `set-column-width "+10%"` | 加宽 10% |
| `Mod+Comma` | `consume-window-into-column` | 把左侧窗口并入当前列 |
| `Mod+Period` | `expel-window-from-column` | 把当前窗口移出列 |
| `Mod+BracketLeft` | `consume-or-expel-window-left` | 向左并入/移出（自动判断） |
| `Mod+BracketRight` | `consume-or-expel-window-right` | 向右并入/移出（自动判断） |

## 截图

由 Noctalia 截图管线处理，保存目录为 `~/Pictures/Screenshots`，文件名模式
`%Y-%m-%d %H-%M-%S.png`，同时复制到剪贴板；区域截图自带标注编辑器。

| 快捷键 | 动作 | 说明 |
| --- | --- | --- |
| `Print` | `noctalia msg screenshot-region` | 交互式区域截图 |
| `Ctrl+Print` | `noctalia msg screenshot-fullscreen` | 当前屏幕整屏 |
| `Alt+Print` | `noctalia msg screenshot-window` | 当前窗口 |

## 媒体键（锁屏时仍生效）

| 快捷键 | 命令 |
| --- | --- |
| `XF86AudioRaiseVolume` | `noctalia msg volume-up` |
| `XF86AudioLowerVolume` | `noctalia msg volume-down` |
| `XF86AudioMute` | `noctalia msg volume-mute` |
| `XF86AudioPlay` | `noctalia msg media toggle` |
| `XF86AudioStop` | `noctalia msg media stop` |
| `XF86AudioPrev` | `noctalia msg media previous` |
| `XF86AudioNext` | `noctalia msg media next` |
| `XF86MonBrightnessUp` | `noctalia msg brightness-up` |
| `XF86MonBrightnessDown` | `noctalia msg brightness-down` |

## niri 内置的鼠标操作（不在 binds 里，改不掉）

| 操作 | 效果 |
| --- | --- |
| `Mod` + 左键拖动 | 移动窗口（含跨列/跨工作区） |
| `Mod` + 右键拖动 | 调整列宽 |
| `Mod` + 滚轮 | 上/下切换工作区 |

## 非按键配置（同文件内）

| 项 | 值 |
| --- | --- |
| 键盘布局 | `us`，默认开启 `numlock` |
| 触摸板 | `tap`（点按）、`natural-scroll` |
| 鼠标 | `accel-speed 0.2` |
| 窗口间距 | `gaps 8` |
| 聚焦环 | 宽 2，激活 `#7aa2f7`，非激活 `#414868` |
| 窗口边框 | `border { off }` |
| 客户端装饰 | `prefer-no-csd` |
| 壁纸 | Noctalia 绘制，当前默认 `color:#1a1b26`；niri 使用透明背景并把 `noctalia-wallpaper` 放入 backdrop |
| 窗口圆角 | 20，`clip-to-geometry`；Noctalia 设置窗口默认浮动 1080x920 |
| 空闲动作 | Noctalia 空闲服务：600s 锁屏、660s 关屏、1800s 锁屏并挂起 |
| 启动时的快捷键面板 | 关闭（`hotkey-overlay { skip-at-startup }`） |

## 输出（显示器）

分辨率/缩放不写在 `niri.nix` 的系统级配置里，而是按主机写在
`home/hosts/<host>.nix` 的 `wayland.windowManager.niri.settings.output`：

- `desktop`：`eDP-1` + `2256x1504@59.999`，scale 1.5

实际 connector 用 `niri msg outputs` 查；名字不匹配时 niri 会忽略整段，只是分辨率
不是最优，不会影响会话启动。

## 修改方式

```bash
# 1. 改 home/desktop/niri.nix（binds / input / layout）
# 2. 生效
cd ~/nixos-config
sudo nixos-rebuild switch --flake "path:$PWD#desktop"
# 3. 只改 niri 配置时也可以直接重启会话（Mod+Shift+E 后重新登录）
```

调试用：

```bash
niri msg action <action>     # 手动触发一个 action，例如 niri msg action screenshot
niri msg outputs             # 显示器列表与当前模式
niri validate -c ~/.config/niri/config.kdl   # 校验语法
```
