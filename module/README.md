# vivo 相机机型特性切换模块（X200s / X200 Pro mini）

通过覆盖 `ro.product.model.bbk`，在 **vivo X200s（PD2458）** 与 **vivo X200 Pro mini（PD2419，原生）** 两种配置之间切换。

## 两种模式

| 模式 | 代号 | 效果 |
|---|---|---|
| vivo X200s | PD2458 | 加载 X200s 特性：CCD 风格、人像配方、风光与夜景等；高像素模式不可用 |
| vivo X200 Pro mini | PD2419 | 本机原生配置；同时关闭开机自动覆盖（等同还原） |

## 使用方法

- 安装或更新模块后重启一次生效；之后切换无需重启。
- **界面点选（KernelSU）**：在管理器里点模块卡片的「打开」，面板里只有两个机型按钮，点一下即切换。
- **执行按钮**：在 X200s 与 X200 Pro mini 之间互切（KernelSU / Magisk 均可）。
- **命令行**：

```bash
su -c sh /data/adb/modules/vivo_camera_profile/scripts/status.sh
su -c sh /data/adb/modules/vivo_camera_profile/scripts/set-target.sh x200s
su -c sh /data/adb/modules/vivo_camera_profile/scripts/set-target.sh mini
```

- 切换后会自动 `force-stop` 相机，重新打开相机生效。
- 选择 X200s 会写入 `ENABLE`，开机时由 `post-fs-data.sh` 自动保持；切回 X200 Pro mini 会删除 `ENABLE` 并把属性还原为 `PD2419`。
- 写入属性失败时脚本会报错并保持原状态，不会误报成功；`ENABLE` 与当前属性不一致时 WebUI 会提示。
- `set-target.sh` 只接受 `x200s` / `mini`（或 `PD2458` / `PD2419`），其他代号会被拒绝。

## 注意

- 该属性全局可见，其他读取它的 App 也会看到目标机型。
- 高像素（5000 万）模式不可用：即使切到 X200s 配置也无法启用。
- 不同机型的硬件不同，X200s 的某些模式可能不可用或效果异常。
- 出问题：切回 X200 Pro mini，或在管理器里禁用模块并重启；卸载模块后重启即完全还原。
- 详细原理、风险与免责声明见仓库 README。

## 闪光灯强度

本模块只切换机型配置，不改变闪光灯强度。如需改变闪光灯强度（尤其是 CCD 风格下的闪光灯亮度），
需要配合另一个项目的 LSPosed 模块 **CamCCD**：
[vivo-camera-ccd-flash-hook](https://github.com/achduue/vivo-camera-ccd-flash-hook)。
