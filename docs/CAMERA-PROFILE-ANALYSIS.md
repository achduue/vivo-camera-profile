# 学习分析：vivo 相机如何选择机型特性

目标：让 X200 Pro mini（PD2419）用上 X200s（PD2458）的相机特性。

## 1. 先排除的路线

| 尝试 | 结果 | 结论 |
|---|---|---|
| 改 `ro.product.model` / `ro.vivo.market.name` | 只改显示名 | 功能不看显示名 |
| 改 `/odm/etc/camera/CameraConfig_PD2419.xml`（并入 PD2458 的 SCENE_BOKEH_HIGH_RES 等） | UI 无变化 | 那是 HAL 多帧调校，不是功能开关 |
| 改 `ro.product.device/name`、`ro.boot.vivo.hardware.pcb.detect`，重启 camera 服务 | UI 无变化 | 不是判定入口；`Build.DEVICE` 等在 Zygote 启动时已缓存 |

## 2. 从相机应用里找判定入口

相机 APK：`/system/app/VivoCamera/VivoCamera.apk`（约 392 MB，7 个 dex）。

用 Python + androguard 解析 dex 字节码：

1. 搜功能标识：`STYLE_ID_CCD_VINTAGE_REAR`、`STYLE_ID_FLASH_PORTRAIT`
   → 命中 `com.android.camera.featureprocessor.IMeatKeys$FirstPageName`
2. 顺引用找到风格集合：`StyleDataBase.BACK_PORTRAIT_FLASH_PORTRAIT_SET` 等
3. 继续向上：每个机型一个 `FeatureConfig_meat_<代号>` 类
   （`FeatureConfig_meat_PD2419`、`FeatureConfig_meat_PD2458`……）
4. 查看 `FeatureConfig.generate()` 的字节码，可以看到：

```
SystemProperties.get("ro.product.model.bbk", "unknown")
  → "com.android.camera.featureconfig.FeatureConfig_meat_" + 值
  → Class.forName(...).newInstance()
  → 失败则回退 ro.vivo.product.platform
```

这就是唯一的机型选择器。

## 3. 验证

```bash
su -c 'resetprop -n ro.product.model.bbk PD2458'
su -c 'am force-stop com.android.camera'
```

打开相机 → 人像 → 风格 → 个性：出现 CCD。

> 以上只是临时验证；要持久生效或还原，请用模块的 `set-target.sh x200s` / `set-target.sh mini`
> （会同时管理 `ENABLE`）。只手动 `resetprop` 还原而不删 `ENABLE`，下次开机会再次写成 PD2458。

## 4. 为什么改别的属性无效

`Build.DEVICE`、`Build.MODEL` 这类常量在 Zygote 启动时就从属性缓存进 `Build` 类，
运行期 `resetprop` 不会改变已加载的值；而相机是在自己进程里用 `SystemProperties.get`
现读 `ro.product.model.bbk`，所以只有这个属性有效。

## 5. 持久化

KernelSU / Magisk 模块在 `post-fs-data.sh` 里 `resetprop` 写入，带 `ENABLE` 开关：
`ENABLE` 存在 = 开机保持 X200s（PD2458）；切回 X200 Pro mini（PD2419）会删除 `ENABLE`。
`action.sh` 供管理器「执行」按钮在两种机型间互切，WebUI 供 KernelSU 面板点选。

## 6. 未能实现

- 高像素（5000 万）模式：切到 X200s 配置后仍不可用。
- 4K LIVE：APK 里有 `4K动态`、`4K LIVE` 等文案，但本机没有任何入口，
换 X200s 配置也不出现 —— 属于硬件/能力限制，配置层打不开。
