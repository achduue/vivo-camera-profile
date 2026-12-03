#!/system/bin/sh
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/config.conf"
ORIG="$MODDIR/original.txt"
rm -f "$MODDIR/ENABLE"
if [ -f "$ORIG" ]; then
  resetprop -n "$PROP" "$(cat "$ORIG")" 2>/dev/null
  echo "已关闭并恢复 $PROP=$(cat "$ORIG")；重启相机生效。"
else
  echo "已关闭（ENABLE 已删除）；重启手机完全恢复。"
fi
am force-stop com.android.camera 2>/dev/null
