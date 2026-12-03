#!/system/bin/sh
# 记录原始值，便于精确还原
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/scripts/core.sh"
cur=$(getprop "$(prop_name)")
[ -n "$cur" ] && echo "$cur" > "$MODDIR/original.txt" && echo "已记录原始值: $cur"
