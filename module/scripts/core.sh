#!/system/bin/sh
# 公共函数：仅保留 X200s（PD2458）与 X200 Pro mini（PD2419）两种配置
[ -n "$MODDIR" ] || MODDIR=$(cd "$(dirname "$0")/.." && pwd)

conf_get() {  # conf_get KEY
  sed -n "s/^$1=//p" "$MODDIR/config.conf" 2>/dev/null | tail -1
}

prop_name() {
  local p
  p=$(conf_get PROP)
  echo "${p:-ro.product.model.bbk}"
}

x200s_code() {
  local c
  c=$(conf_get X200S)
  echo "${c:-PD2458}"
}

mini_code() {
  local c
  c=$(conf_get MINI)
  echo "${c:-PD2419}"
}

log() {
  local f="$MODDIR/run.log"
  [ -f "$f" ] && [ "$(wc -c < "$f")" -gt 65536 ] && : > "$f"
  echo "$(date '+%m-%d %H:%M:%S') $*" >> "$f"
}

apply_code() {  # apply_code CODE：写属性并确认生效，再重启相机；失败返回非 0
  local code="$1" prop cur
  prop=$(prop_name)
  if ! command -v resetprop >/dev/null 2>&1; then
    echo "找不到 resetprop，无法写入 $prop" >&2
    return 1
  fi
  if ! resetprop -n "$prop" "$code"; then
    echo "写入属性失败：$prop=$code" >&2
    return 1
  fi
  cur=$(getprop "$prop" 2>/dev/null)
  if [ "$cur" != "$code" ]; then
    echo "属性未生效：$prop=${cur:-空}" >&2
    return 1
  fi
  am force-stop com.android.camera 2>/dev/null || true
  log "apply $prop=$code"
  return 0
}

use_x200s() {
  apply_code "$(x200s_code)" || return 1
  if ! touch "$MODDIR/ENABLE" 2>/dev/null; then
    echo "属性已切到 vivo X200s，但写入 ENABLE 失败；重启后会回到 vivo X200 Pro mini" >&2
    return 1
  fi
  echo "已切换到 vivo X200s（$(x200s_code)），重新打开相机生效"
}

use_mini() {
  apply_code "$(mini_code)" || return 1
  if ! rm -f "$MODDIR/ENABLE" 2>/dev/null; then
    echo "属性已还原为 vivo X200 Pro mini，但删除 ENABLE 失败；下次开机会再次切到 vivo X200s" >&2
    return 1
  fi
  echo "已切换到 vivo X200 Pro mini（$(mini_code)），重新打开相机生效"
}

set_profile() {  # set_profile x200s | mini（也接受 PD2458 / PD2419）
  local code
  code=$(printf '%s' "$1" | tr 'A-Z' 'a-z')
  case "$code" in
    x200s|pd2458|"$(x200s_code | tr 'A-Z' 'a-z')") use_x200s ;;
    mini|pd2419|"$(mini_code | tr 'A-Z' 'a-z')") use_mini ;;
    *) echo "只支持 x200s（PD2458）或 mini（PD2419）" >&2; return 1 ;;
  esac
}

is_x200s() {  # 当前属性是否为 X200s 代号（「执行」按钮据此互切）
  [ "$(getprop "$(prop_name)" 2>/dev/null)" = "$(x200s_code)" ]
}

print_status() {
  local prop cur state profile
  prop=$(prop_name)
  cur=$(getprop "$prop" 2>/dev/null)
  if [ -f "$MODDIR/ENABLE" ]; then state=on; else state=off; fi
  case "$cur" in
    "$(x200s_code)") profile=x200s ;;
    "$(mini_code)") profile=mini ;;
    *) profile=unknown ;;
  esac
  echo "state=$state"
  echo "profile=$profile"
  echo "current=$cur"
  echo "prop=$prop"
  echo "x200s=$(x200s_code)"
  echo "mini=$(mini_code)"
}
