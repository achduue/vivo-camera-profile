#!/system/bin/sh
# WebUI 调用：切换到指定机型代号并立即生效
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
CODE="$1"
[ -n "$CODE" ] || { echo "缺少代号"; exit 1; }
case "$CODE" in
  [A-Za-z0-9_]*) ;;
  *) echo "代号非法"; exit 1;;
esac
. "$MODDIR/config.conf" 2>/dev/null
[ -n "$PROP" ] || PROP=ro.product.model.bbk
if grep -q '^TARGET=' "$MODDIR/config.conf" 2>/dev/null; then
  sed -i "s/^TARGET=.*/TARGET=$CODE/" "$MODDIR/config.conf"
else
  echo "TARGET=$CODE" >> "$MODDIR/config.conf"
fi
touch "$MODDIR/ENABLE"
resetprop -n "$PROP" "$CODE" 2>/dev/null
am force-stop com.android.camera 2>/dev/null
echo "已切换: $PROP=$CODE（重新打开相机生效）"
