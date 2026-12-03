#!/system/bin/sh
MODDIR=${0%/*}
. "$MODDIR/config.conf" 2>/dev/null
[ -n "$PROP" ] || PROP=ro.product.model.bbk
LIST="PD2458 PD2456 PD2465 PD2436 PD2505 PD2415 PD2445 PD2452 PD2453 PD2463"
if [ -f "$MODDIR/ENABLE" ]; then
  CUR=$(getprop "$PROP")
  NEXT=""
  for c in $LIST; do
    if [ "$c" = "$CUR" ]; then
      NEXT=$(echo "$LIST" | tr ' ' '\n' | grep -A1 "^$c$" | tail -1)
      [ "$NEXT" = "$c" ] && NEXT=""
      break
    fi
  done
  if [ -z "$NEXT" ]; then
    rm -f "$MODDIR/ENABLE"
    ORIG=PD2419; [ -f "$MODDIR/original.txt" ] && ORIG=$(cat "$MODDIR/original.txt")
    resetprop -n "$PROP" "$ORIG"; am force-stop com.android.camera
    echo "已关闭，还原 $PROP=$ORIG"
  else
    sed -i "s/^TARGET=.*/TARGET=$NEXT/" "$MODDIR/config.conf"
    resetprop -n "$PROP" "$NEXT"; am force-stop com.android.camera
    echo "已切换到 $NEXT（再点一次试下一个）"
  fi
else
  . "$MODDIR/config.conf"
  touch "$MODDIR/ENABLE"
  resetprop -n "$PROP" "$TARGET"; am force-stop com.android.camera
  echo "已开启：$PROP=$TARGET"
fi
