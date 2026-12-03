#!/system/bin/sh
# WebUI：关闭并还原
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/scripts/core.sh"
restore_original
