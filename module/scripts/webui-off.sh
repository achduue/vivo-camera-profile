#!/system/bin/sh
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/config.conf" 2>/dev/null
[ -n "$PROP" ] || PROP=ro.product.model.bbk
ORIG=PD2419
[ -f "$MODDIR/original.txt" ] && ORIG=$(cat "$MODDIR/original.txt")
rm -f "$MODDIR/ENABLE"
resetprop -n "$PROP" "$ORIG" 2>/dev/null
am force-stop com.android.camera 2>/dev/null
echo "已关闭并还原: $PROP=$ORIG"
