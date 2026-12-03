#!/system/bin/sh
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/config.conf"
touch "$MODDIR/ENABLE"
resetprop -n "$PROP" "$TARGET" 2>/dev/null
am force-stop com.android.camera 2>/dev/null
echo "已启用（$PROP=$TARGET），重启相机生效；开机后自动保持。"
