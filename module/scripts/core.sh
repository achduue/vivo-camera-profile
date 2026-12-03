#!/system/bin/sh
# 公共函数：被其它脚本 source
[ -n "$MODDIR" ] || MODDIR=$(cd "$(dirname "$0")/.." && pwd)

conf_get() {  # conf_get KEY
  sed -n "s/^$1=//p" "$MODDIR/config.conf" 2>/dev/null | tail -1
}

prop_name() {
  local p
  p=$(conf_get PROP)
  echo "${p:-ro.product.model.bbk}"
}

target_code() {
  local t
  t=$(conf_get TARGET)
  echo "${t:-PD2458}"
}

original_code() {
  local o
  o=$(cat "$MODDIR/original.txt" 2>/dev/null)
  echo "${o:-PD2419}"
}

log() {
  local f="$MODDIR/run.log"
  [ -f "$f" ] && [ "$(wc -c < "$f")" -gt 65536 ] && : > "$f"
  echo "$(date '+%m-%d %H:%M:%S') $*" >> "$f"
}

write_target() {  # 写回 config.conf 的 TARGET
  local code="$1" tmp="$MODDIR/config.conf.tmp"
  { sed "s/^TARGET=.*/TARGET=$code/" "$MODDIR/config.conf" | grep -q '^TARGET=' || true; } 2>/dev/null
  sed "s/^TARGET=.*/TARGET=$code/" "$MODDIR/config.conf" > "$tmp" 2>/dev/null
  grep -q '^TARGET=' "$tmp" 2>/dev/null || echo "TARGET=$code" >> "$tmp"
  mv "$tmp" "$MODDIR/config.conf"
}

apply_code() {  # apply_code CODE：写属性 + 重启相机
  local code="$1" prop
  prop=$(prop_name)
  resetprop -n "$prop" "$code" 2>/dev/null
  am force-stop com.android.camera 2>/dev/null
  log "apply $prop=$code"
  echo "已切换：$prop=$code（重新打开相机生效）"
}

restore_original() {
  local prop orig
  prop=$(prop_name); orig=$(original_code)
  rm -f "$MODDIR/ENABLE"
  resetprop -n "$prop" "$orig" 2>/dev/null
  am force-stop com.android.camera 2>/dev/null
  log "restore $prop=$orig"
  echo "已关闭并还原：$prop=$orig（重新打开相机生效）"
}

print_status() {
  local prop cur en
  prop=$(prop_name); cur=$(getprop "$prop")
  en="off"; [ -f "$MODDIR/ENABLE" ] && en="on"
  echo "state=$en"
  echo "current=$cur"
  echo "target=$(target_code)"
}
