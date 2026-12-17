# 更新记录

## v1.4.2 — 注明闪光灯强度需配合 LSPosed 模块

- README、模块内 README、WebUI 注明：本模块只切换机型配置，不改变闪光灯强度；
  如需改变闪光灯强度，需配合另一个项目的 LSPosed 模块 CamCCD
  （[vivo-camera-ccd-flash-hook](https://github.com/achduue/vivo-camera-ccd-flash-hook)）。

## v1.4.1 — 注明高像素模式不可用

- WebUI、README、模块内 README、`module.prop` 移除「5000 万高像素」表述，明确标注**高像素（5000 万）模式不可用**。
- 文案不再宣称切到 X200s 可用高像素模式。

## v1.4.0 — 精简为 X200s / X200 Pro mini 双机型切换

**精简**
- 只保留两种模式：vivo X200s（PD2458）与 vivo X200 Pro mini（PD2419，原生）。
- 删除旧版中 PD2456、PD2465、PD2436、PD2505、PD2415、PD2445、PD2452、PD2453、PD2463 共 9 个其他机型切换。
- 删除「关闭并还原」独立按钮：切回 X200 Pro mini 即还原原生并删除 `ENABLE`，不再开机覆盖。
- WebUI 只保留两个机型按钮；`action.sh` 在两个机型之间互切。
- 删除冗余脚本：`init-original.sh`、`enable.sh`、`disable.sh`、`webui-apply.sh`、`webui-off.sh`、`webui-status.sh`；WebUI 直接调用 `set-target.sh` / `status.sh`。

**其他**
- `set-target.sh` 只接受 `x200s` / `mini`（或 `PD2458` / `PD2419`），其他代号会被拒绝。
- 配置项改为 `PROP / X200S / MINI`。
- WebUI 状态按当前实际属性显示机型；`ENABLE` 与当前属性不一致时（如旧版本升级残留）显示提示。
- 切换改为先写属性并回读确认，成功后才改 `ENABLE`；写入失败时返回非 0 并报错，不再误报成功。
- WebUI 对非 0 退出码一律按失败处理，错误提示不再被刷新清掉。
- `action.sh` / `post-fs-data.sh` 的 `MODDIR` 改为 `dirname "$0"`，相对路径调用也正确。
- 安装/更新说明改为需重启一次生效；还原命令补充删除 `ENABLE`。

## v1.3.1 — WebUI 修复与脚本重构

**修复**
- WebUI 读不到状态（界面显示「已关闭 · 当前 ?」）。
  原因：KernelSU WebUI 的桥接是回调式 `ksu.exec(cmd, optionsJson, callbackName)`，
  native 侧回调 `window[callbackName](errno, stdout, stderr)`；此前按 Promise 方式调用，
  返回值是 `undefined`，解析不到 `state/current/target`。
  现在用 `execRaw()` 封装回调 + 15 秒超时 + 错误兜底，状态解析稳定。
- 面板按钮状态：当前启用的配置会高亮，执行过程中按钮禁用，避免连点。
- `run.log` 超过 64KB 自动清空，避免长期占用。

**重构**
- 新增 `scripts/core.sh`：`prop_name / target_code / original_code / write_target /
  apply_code / restore_original / print_status / log` 统一实现。
- `set-target.sh`、`enable.sh`、`disable.sh`、`webui-apply.sh`、`webui-off.sh`、
  `webui-status.sh`、`action.sh` 全部改为薄封装，删除重复逻辑。
- `post-fs-data.sh` 复用同一套函数，开机只会写一次属性。

**验证**
```
webui-status.sh   → state=on  current=PD2458 target=PD2458
webui-apply.sh PD2456 → 已切换 PD2456
webui-off.sh      → 已还原 PD2419
webui-apply.sh PD2458 → 已切换 PD2458
```

## v1.3.0 — WebUI 点选切换

- 新增 `webroot/index.html`：KernelSU 管理器里出现「打开」按钮，面板内直接点选配置。
- 分组：推荐（X200s）/ 特色玩法（蔡司色彩、微电影、电影人像、文档矫正）/ 其他。
- 面板实时显示开关状态、当前属性值，支持「关闭并还原」。
- 「执行」按钮改为循环切换：依次遍历已测配置，关闭状态下第一次点击为开启。

## v1.2.1 — 免责声明

- README、模块内 `README.md`、Release 说明均加入中英文免责声明。
- 明确：仅供个人学习与技术研究；修改系统属性可能影响稳定性、OTA、完整性校验、
  银行/支付类应用与厂商服务；风险自负；与 vivo 官方无关。

## v1.2.0 — 一键切换

- 新增 `action.sh`：管理器「执行」按钮一键开/关。
- `post-fs-data.sh` 在存在 `ENABLE` 时开机自动应用。
- 支持 `set-target.sh` 切换任意 vivo 机型代号。

## v1.1.0 — 初版

- `config.conf` 可配置属性名与目标代号（默认 `ro.product.model.bbk` / `PD2458`）。
- 提供 `enable / disable / status / init-original` 脚本。
- 原理：相机 `FeatureConfig.generate()` 读取该属性并反射加载
  `FeatureConfig_meat_<代号>`，切换代号即切换相机功能集。
