#!/system/bin/sh
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/scripts/core.sh"
touch "$MODDIR/ENABLE"
apply_code "$(target_code)"
