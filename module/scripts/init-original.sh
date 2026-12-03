#!/system/bin/sh
# 首次使用前记录原始值，便于精确还原
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/config.conf"
CUR=$(getprop "$PROP")
[ -n "$CUR" ] && echo "$CUR" > "$MODDIR/original.txt" && echo "已记录原始值: $CUR"
