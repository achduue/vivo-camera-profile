# vivo 相机机型特性切换（KernelSU / Magisk 模块）

通过覆盖一个系统属性，让 vivo 相机加载**另一台机型**的特性配置。

实测：vivo X200 Pro mini（PD2419）→ 设为 `PD2458`（X200s）后，相机出现
**CCD 风格**、人像配方、5000 万高像素、风光与夜景等 X200s 特性。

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

## 已知代号

| 代号 | 机型 |
|---|---|
| PD2419 | vivo X200 Pro mini |
| PD2458 | vivo X200s |
| PD2458F_EX | 同系列变体 |

## 界面点选（WebUI，v1.3.0+）

模块内置 `webroot/index.html`，KernelSU 管理器里模块卡片会出现「打开」按钮：
点开后是一组配置按钮（推荐 / 特色玩法 / 其他 / 关闭并还原），点一下即切换，
顶部实时显示当前启用的代号。

「执行」按钮仍然保留：每点一次循环切到下一个配置。

## 安装

把 `build.sh` 生成（或 Release 里提供）的 zip 装进 KernelSU / Magisk：

```bash
bash build.sh            # 生成 dist/vivo_camera_profile.zip
```

管理器里安装 zip，然后**不用重启**，点模块卡片的「执行」按钮即可切换开关。

## 一键切换

模块自带 `action.sh`，在 KernelSU / Magisk 管理器里表现为「执行」按钮：

- 当前关闭 → 点击开启，写入 `ro.product.model.bbk=PD2458`
- 当前开启 → 点击关闭，还原原始代号

切换后会自动 `force-stop` 相机，重新打开相机生效。

命令行等价操作：

```bash
su -c sh /data/adb/modules/vivo_camera_profile/scripts/status.sh
su -c sh /data/adb/modules/vivo_camera_profile/scripts/set-target.sh PD2458
su -c sh /data/adb/modules/vivo_camera_profile/scripts/disable.sh
```

## 还原

```bash
su -c sh /data/adb/modules/vivo_camera_profile/scripts/disable.sh
# 或
su -c 'resetprop -n ro.product.model.bbk PD2419; am force-stop com.android.camera'
```

## 注意

- 该属性全局可见，其他读它的应用也会识别成目标机型。
- 不同机型硬件不同，某些模式可能不可用、黑屏或效果异常。
- 不要顺手改 `ro.product.device` / `ro.build.fingerprint`，会影响 OTA 与完整性校验，且对相机无效（已验证）。
- 已实测：想开 4K LIVE 不行——本机没有该能力入口，配置层打不开。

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
