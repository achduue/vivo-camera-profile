#!/usr/bin/env bash
# 打包模块 zip（module.prop 在 zip 根目录）
set -e
cd "$(dirname "$0")/module"
mkdir -p ../dist
out="../dist/vivo_camera_profile.zip"
rm -f "$out"
zip -qr "$out" module.prop config.conf post-fs-data.sh action.sh README.md scripts webroot
echo "built: $(cd .. && pwd)/dist/vivo_camera_profile.zip"
