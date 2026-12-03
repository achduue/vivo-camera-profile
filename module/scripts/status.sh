#!/system/bin/sh
MODDIR=$(cd "$(dirname "$0")/.." && pwd)
. "$MODDIR/scripts/core.sh"
print_status
echo "prop=$(prop_name)"
echo "original=$(original_code)"
