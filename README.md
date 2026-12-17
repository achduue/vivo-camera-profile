# vivo 相机机型特性切换（KernelSU / Magisk 模块）

通过覆盖一个系统属性，让 vivo 相机加载**另一台机型**的特性配置。

实测：vivo X200 Pro mini（PD2419）→ 设为 `PD2458`（X200s）后，相机出现
**CCD 风格**、人像配方、风光与夜景等 X200s 特性（**高像素模式不可用**）。

> 只改属性，不改 APK、不碰系统分区，可一键还原。

---

## 原理

vivo 相机启动时（`com.android.camera.featureconfig.FeatureConfig.generate()`）：

```java
String project = SystemProperties.get("ro.product.model.bbk", "unknown");
Class.forName("com.android.camera.featureconfig.FeatureConfig_meat_" + project);
```

属性值是机型代号，拼接成配置类名后反射实例化，决定相机有哪些模式/风格/配方。
把代号指向别的机型，就借用那台机器的特性配置。

实现原理与学习分析见 [docs/CAMERA-PROFILE-ANALYSIS.md](docs/CAMERA-PROFILE-ANALYSIS.md)。

## 支持的机型

| 代号 | 机型 | 说明 |
|---|---|---|
| PD2458 | vivo X200s | 模块开启：CCD 风格、人像配方等（高像素模式不可用） |
| PD2419 | vivo X200 Pro mini | 原生配置（本机原值）：切回即还原并关闭开机覆盖 |

模块只在这两种模式之间切换，不提供其他机型代号。

## 界面点选（WebUI，KernelSU）

模块内置 `webroot/index.html`，KernelSU 管理器里模块卡片会出现「打开」按钮：
点开后只有两个机型按钮（vivo X200s / vivo X200 Pro mini），点一下即切换，
顶部实时显示当前实际生效的机型与属性值。状态不一致时（例如旧版本升级残留）会显示提示。
Magisk 管理器没有 WebUI 面板，请用「执行」按钮或命令行。

## 安装

把 `build.sh` 生成（或 Release 里提供）的 zip 装进 KernelSU / Magisk：

```bash
bash build.sh            # 生成 dist/vivo_camera_profile.zip
```

管理器里安装或更新 zip 后**重启一次**生效；之后切换**无需重启**，
点模块卡片的「执行」按钮（KernelSU 也可点「打开」面板）即可切换。

## 一键切换

模块自带 `action.sh`，在 KernelSU / Magisk 管理器里表现为「执行」按钮：

- 当前为 X200 Pro mini（原生）→ 点击切到 X200s：写入 `ro.product.model.bbk=PD2458`，创建 `ENABLE`，开机自动保持
- 当前为 X200s → 点击切回 X200 Pro mini：还原 `PD2419`，删除 `ENABLE`，停止开机覆盖

切换后会自动 `force-stop` 相机，重新打开相机生效。写入属性失败时脚本会报错并保持原状态，不会误报成功。
若 `ENABLE` 与当前属性不一致（如旧版本升级残留），WebUI 会提示，点一下对应机型按钮即可修正。

命令行等价操作：

```bash
su -c sh /data/adb/modules/vivo_camera_profile/scripts/status.sh
su -c sh /data/adb/modules/vivo_camera_profile/scripts/set-target.sh x200s
su -c sh /data/adb/modules/vivo_camera_profile/scripts/set-target.sh mini
```

`set-target.sh` 只接受 `x200s` / `mini`（或 `PD2458` / `PD2419`）。

## 还原

```bash
su -c sh /data/adb/modules/vivo_camera_profile/scripts/set-target.sh mini
# 或（手动还原时务必同时删除 ENABLE，否则下次开机会再切回 X200s）
su -c 'rm -f /data/adb/modules/vivo_camera_profile/ENABLE; resetprop -n ro.product.model.bbk PD2419; am force-stop com.android.camera'
```

## 注意

- 该属性全局可见，其他读它的应用也会识别成目标机型。
- 不同机型硬件不同，某些模式可能不可用、黑屏或效果异常。
- 不要顺手改 `ro.product.device` / `ro.build.fingerprint`，会影响 OTA 与完整性校验，且对相机无效（已验证）。
- 高像素（5000 万）模式不可用：即使切到 X200s 配置也无法启用。
- 已实测：想开 4K LIVE 不行——本机没有该能力入口，配置层打不开。

## 闪光灯强度

本模块只切换相机机型配置，**不改变闪光灯强度**。如需改变闪光灯强度（尤其是 CCD 风格下的闪光灯亮度），
需要配合另一个项目的 LSPosed 模块 **CamCCD**：
[vivo-camera-ccd-flash-hook](https://github.com/achduue/vivo-camera-ccd-flash-hook)。

## 免责声明

> 本项目仅供**个人学习与技术研究**使用。

- 修改系统属性可能导致设备不稳定、个别功能异常，甚至需要重装系统；**使用前请确认你能自行恢复**（至少知道如何回滚属性 / 进入管理器禁用模块 / 重刷固件）。
- 可能会影响 OTA 升级、系统完整性校验、Play Integrity、银行/支付类应用以及 vivo 官方服务；由此产生的问题由使用者自行承担。
- 不同机型、不同系统版本的相机实现可能不同，本项目不保证在任意设备上可用或效果一致（可能出现模式不可用、黑屏、相机异常）。
- 本项目与 vivo 官方无关，未包含或分发任何 vivo 私有代码或资源，仅通过公开可见的系统属性切换机型代号。
- 作者不对因使用本项目造成的任何直接或间接损失负责。**下载、安装即表示你已理解并接受上述风险。**

## Disclaimer

This project is for **personal study and research only**. It changes a system property and may
affect system stability, OTA updates, integrity checks, banking/payment apps and vendor services.
No warranty of any kind; use at your own risk. Not affiliated with vivo. The author is not liable
for any damage or loss caused by using this project.

## 更新记录

见 [CHANGELOG.md](CHANGELOG.md)。

## 许可

GPL-3.0
