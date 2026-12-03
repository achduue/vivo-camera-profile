#!/system/bin/sh
# 用法: set-target.sh <代号>  例: set-target.sh PD2458
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
NEW="$1"
[ -n "$NEW" ] || { echo "用法: $0 <代号，如 PD2458>"; exit 1; }
case "$NEW" in
  [A-Za-z0-9_-]*) ;;
  *) echo "代号只允许字母数字下划线横线"; exit 1;;
esac
sed -i "s/^TARGET=.*/TARGET=$NEW/" "$MODDIR/config.conf" 2>/dev/null || \
  { grep -v '^TARGET=' "$MODDIR/config.conf" > "$MODDIR/config.conf.tmp"; echo "TARGET=$NEW" >> "$MODDIR/config.conf.tmp"; mv "$MODDIR/config.conf.tmp" "$MODDIR/config.conf"; }
. "$MODDIR/config.conf"
touch "$MODDIR/ENABLE"
resetprop -n "$PROP" "$TARGET" 2>/dev/null
am force-stop com.android.camera 2>/dev/null
echo "已切换到 $TARGET（$PROP）并应用到当前；重启相机生效。"
