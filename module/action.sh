#!/system/bin/sh
# 模块「执行」按钮：一键切换 开/关
MODDIR=${0%/*}
. "$MODDIR/config.conf" 2>/dev/null
[ -n "$PROP" ] || PROP=ro.product.model.bbk
[ -n "$TARGET" ] || TARGET=PD2458
LOG="$MODDIR/action.log"
log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }

if [ -f "$MODDIR/ENABLE" ]; then
  # 当前开启 → 关闭并还原
  rm -f "$MODDIR/ENABLE"
  ORIG=PD2419
  [ -f "$MODDIR/original.txt" ] && ORIG=$(cat "$MODDIR/original.txt")
  command -v resetprop >/dev/null 2>&1 && resetprop -n "$PROP" "$ORIG"
  am force-stop com.android.camera 2>/dev/null
  log "disabled -> $PROP=$ORIG"
  echo "已关闭，已还原 $PROP=$ORIG（相机请重新打开）"
else
  # 当前关闭 → 开启
  touch "$MODDIR/ENABLE"
  command -v resetprop >/dev/null 2>&1 && resetprop -n "$PROP" "$TARGET"
  am force-stop com.android.camera 2>/dev/null
  log "enabled -> $PROP=$TARGET"
  echo "已开启，$PROP=$TARGET（相机请重新打开，人像→风格→个性 可见 CCD）"
fi
