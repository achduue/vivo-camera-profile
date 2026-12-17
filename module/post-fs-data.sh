#!/system/bin/sh
# 开机自动应用：仅当 ENABLE 存在（当前为 X200s 模式）
MODDIR=$(cd "$(dirname "$0")" && pwd)
[ -f "$MODDIR/ENABLE" ] || exit 0
[ -f "$MODDIR/scripts/core.sh" ] || exit 0
. "$MODDIR/scripts/core.sh"
if ! apply_code "$(x200s_code)" >/dev/null 2>&1; then
  log "boot apply failed: $(x200s_code)"
fi
exit 0
