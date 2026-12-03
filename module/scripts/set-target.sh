#!/system/bin/sh
# CLI：set-target.sh PD2456
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/scripts/core.sh"
CODE="$1"
[ -n "$CODE" ] || { echo "用法: $0 <代号，如 PD2456>"; exit 1; }
case "$CODE" in [A-Za-z0-9_]*) ;; *) echo "代号只允许字母数字下划线"; exit 1;; esac
write_target "$CODE"
touch "$MODDIR/ENABLE"
apply_code "$CODE"
