#!/system/bin/sh
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/config.conf"
echo "模块:      vivo_camera_profile"
echo "启用:      $([ -f "$MODDIR/ENABLE" ] && echo yes || echo no)"
echo "属性:      $PROP"
echo "目标值:    $TARGET"
echo "当前值:    $(getprop "$PROP")"
echo "相机进程:  $(pidof com.android.camera >/dev/null 2>&1 && echo running || echo stopped)"
