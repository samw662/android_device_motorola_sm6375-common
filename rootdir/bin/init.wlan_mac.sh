#!/vendor/bin/sh
# Generate a unique locally-administered WLAN MAC address if one
# does not already exist in the persist partition.
#
# The cnss_utils driver warns "WLAN MAC address is not set" when
# /mnt/vendor/persist/wlan_mac.bin is missing, causing all devices
# to fall back to the same hardcoded MAC from WCNSS_qcom_cfg.ini.

MAC_FILE="/mnt/vendor/persist/wlan_mac.bin"

if [ -e "$MAC_FILE" ] || [ -L "$MAC_FILE" ]; then
    exit 0
fi

# Generate a random locally-administered unicast MAC
# Byte 0: set bit 1 (locally administered), clear bit 0 (unicast)
IFS= read -r UUID < /proc/sys/kernel/random/uuid || exit 1
RANDOM_HEX=${UUID//-/}
RANDOM_HEX=${RANDOM_HEX:0:12}
case "$RANDOM_HEX" in
    ????????????) ;;
    *) exit 1 ;;
esac
case "$RANDOM_HEX" in
    *[!0-9a-fA-F]*) exit 1 ;;
esac
BYTE0=$(printf '%02x' $(( (0x${RANDOM_HEX:0:2} | 0x02) & 0xfe )))
MAC="${BYTE0}${RANDOM_HEX:2}"

# Write in the format expected by cnss_utils
umask 022
set -C
printf 'Intf0MacAddress=%s\nEND\n' "$MAC" > "$MAC_FILE"
