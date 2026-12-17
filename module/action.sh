#!/system/bin/sh
# 模块「执行」按钮：在 X200s 与 X200 Pro mini 之间切换
MODDIR=$(cd "$(dirname "$0")" && pwd)
. "$MODDIR/scripts/core.sh"

if is_x200s; then
  use_mini
else
  use_x200s
fi
