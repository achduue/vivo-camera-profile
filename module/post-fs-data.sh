#!/system/bin/sh
# 开机自动应用（仅当 ENABLE 存在）
MODDIR=${0%/*}
[ -f "$MODDIR/ENABLE" ] || exit 0
[ -f "$MODDIR/scripts/core.sh" ] || exit 0
. "$MODDIR/scripts/core.sh"
apply_code "$(target_code)" >/dev/null 2>&1
