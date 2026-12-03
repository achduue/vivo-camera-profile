#!/system/bin/sh
# WebUI：切换到指定代号
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/scripts/core.sh"
CODE="$1"
[ -n "$CODE" ] || { echo "缺少代号"; exit 1; }
case "$CODE" in [A-Za-z0-9_]*) ;; *) echo "代号非法"; exit 1;; esac
write_target "$CODE"
touch "$MODDIR/ENABLE"
apply_code "$CODE"
