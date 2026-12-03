#!/system/bin/sh
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/config.conf" 2>/dev/null
[ -n "$PROP" ] || PROP=ro.product.model.bbk
EN="off"; [ -f "$MODDIR/ENABLE" ] && EN="on"
CUR=$(getprop "$PROP")
TGT=${TARGET:-unknown}
echo "state=$EN"
echo "current=$CUR"
echo "target=$TGT"
