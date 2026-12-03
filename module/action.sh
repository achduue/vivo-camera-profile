#!/system/bin/sh
# 模块「执行」按钮：循环切换配置；关闭状态下第一次点击为开启
MODDIR=${0%/*}
. "$MODDIR/scripts/core.sh"

LIST="PD2458 PD2456 PD2465 PD2436 PD2505 PD2415 PD2445 PD2452 PD2453 PD2463"
if [ ! -f "$MODDIR/ENABLE" ]; then
  touch "$MODDIR/ENABLE"
  apply_code "$(target_code)"
  exit 0
fi

cur=$(getprop "$(prop_name)")
next=""; seen=0
for c in $LIST; do
  if [ "$seen" = 1 ]; then next=$c; break; fi
  [ "$c" = "$cur" ] && seen=1
done
if [ -n "$next" ]; then
  write_target "$next"
  apply_code "$next"
else
  restore_original
fi
