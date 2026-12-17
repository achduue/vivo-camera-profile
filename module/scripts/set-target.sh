#!/system/bin/sh
# 命令行切换：set-target.sh x200s | mini
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/scripts/core.sh"
[ -n "$1" ] || { echo "用法: $0 x200s | mini（或 PD2458 / PD2419）"; exit 1; }
set_profile "$1"
