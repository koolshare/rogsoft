#!/bin/sh
. /koolshare/scripts/base.sh

# Compatibility RPC for older web pages. Preserve empty fields as TSV and
# let the helper escape the names and values in a single JSON document.
interface_rows() {
    local dev info addr hw rx tx
    for dev in $(ifconfig | awk '/^tailscale/{print $1}'); do
        info=$(ifconfig "$dev") || continue
        addr=$(printf '%s\n' "$info" | sed -n 's/.*inet addr:\([0-9.]*\).*/\1/p' | head -n1)
        hw=$(printf '%s\n' "$info" | grep -Eo '([[:xdigit:]]{1,2}:){5}[[:xdigit:]]{1,2}' | head -n1)
        rx=$(printf '%s\n' "$info" | sed -n 's/.*RX bytes:[0-9]* (\([^)]*\)).*/\1/p' | head -n1)
        tx=$(printf '%s\n' "$info" | sed -n 's/.*TX bytes:[0-9]* (\([^)]*\)).*/\1/p' | head -n1)
        printf '%s\t%s\t%s\t%s\t%s\n' "$dev" "$addr" "$hw" "$rx" "$tx"
    done
}

data=$(interface_rows | /koolshare/scripts/tailscale_json legacy) || exit 1
if [ "$data" = '{}' ]; then
    http_response empty
    exit 1
fi
http_response "$(printf '%s' "$data" | base64 | tr -d '\n')"
