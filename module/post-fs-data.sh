#!/system/bin/sh
# 仅在存在 ENABLE 时生效；开机由 KernelSU/Magisk 执行
MODDIR=${0%/*}
LOG="$MODDIR/run.log"
log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }
[ -f "$MODDIR/ENABLE" ] || { log "disabled"; exit 0; }
[ -f "$MODDIR/config.conf" ] || { log "missing config.conf"; exit 0; }
. "$MODDIR/config.conf"
[ -n "$PROP" ] && [ -n "$TARGET" ] || { log "bad config"; exit 0; }
if command -v resetprop >/dev/null 2>&1; then
  resetprop -n "$PROP" "$TARGET" && log "OK $PROP=$TARGET" || log "FAIL $PROP=$TARGET"
else
  log "resetprop 不可用，跳过（KernelSU 下 system.prop 请手工设置）"
fi
