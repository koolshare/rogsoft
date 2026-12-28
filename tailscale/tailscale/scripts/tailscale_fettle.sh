#!/bin/sh

. /koolshare/scripts/base.sh
ts_json=/koolshare/scripts/tailscale_json

# LocalAPI avoids decompressing and starting the Go CLI on each page refresh.
status_json() {
    local status
    status=$(curl -fsS --noproxy '*' --max-time 2 \
        --unix-socket /var/run/tailscale/tailscaled.sock \
        'http://local-tailscaled.sock/localapi/v0/status?peers=false' 2>/dev/null) && {
        printf '%s\n' "$status"
        return 0
    }
    /koolshare/bin/tailscale status --json --peers=false 2>/dev/null
}

if [ "$1" = "--status-json" ]; then
    status_json
    exit $?
fi

# One sample serves both status and transfer counters. Keep bytes as decimal
# strings so larger totals survive JSON encoding on 32-bit firmware.
status_snapshot() {
    local dev rx tx addr rows status memory
    rows=$(
        for dev in /sys/class/net/tailscale*; do
            [ -d "$dev/statistics" ] || continue
            read -r rx < "$dev/statistics/rx_bytes" && read -r tx < "$dev/statistics/tx_bytes" || continue
            addr=$(ip -o -4 addr show dev "${dev##*/}" 2>/dev/null | awk 'NR==1 {split($4,a,"/"); print a[1]}')
            printf '%s\t%s\t%s\t%s\n' "${dev##*/}" "$addr" "$rx" "$tx"
        done
    )
    status=
    if [ -n "$pid" ]; then status=$(status_json); fi
    memory=$(/koolshare/scripts/tailscale_mem info "$(dbus get tailscale_mem_mode)" "$pid" 2>/dev/null) || memory=null
    printf '%s' "${status:-null}" | "$ts_json" snapshot "$memory" "$pid" "$mark" "$rows"
}

mark=$(cat /proc/sys/net/ipv4/conf/all/src_valid_mark 2>/dev/null)
case "$mark" in 0|1) ;; *) mark=unknown ;; esac
pid=$(pidof tailscaled)
# Only return the last 250 lines / 24 KiB, even for a legacy uncapped log.
# The leading literal keeps an empty result distinguishable from an RPC error.
if [ "$2" = core_log ]; then
    text=$(
        for f in /tmp/.tailscaled-previous.log /tmp/upload/tailscaled_log.txt; do
            if [ -f "$f" ] && [ ! -L "$f" ]; then tail -c 24576 "$f" 2>/dev/null; fi
        done | tail -c 24576 | tail -n 250 | base64 | tr -d '\n'
    )
    http_response "log:$text"
    exit $?
fi
if [ "$2" = snapshot ]; then
    sample=$(status_snapshot) || exit 1
    http_response "$(printf '%s' "$sample" | base64 | tr -d '\n')"
    exit $?
fi
if [ -z "$pid" ]; then
    http_response "tailscaled 进程未运行@@已停止@@@@${mark}"
    exit 0
fi
status=$(status_json)
version=$(printf '%s' "$status" | "$ts_json" version)
state=$(printf '%s' "$status" | "$ts_json" state)
url=""
case "$state" in
    Running) label="已连接" ;;
    NeedsLogin)
        label="等待登录授权"
        url=$(printf '%s' "$status" | "$ts_json" auth)
        ;;
    NeedsMachineAuth) label="等待管理员批准此设备" ;;
    Stopped) label="已停止连接" ;;
    *) label="正在连接…" ;;
esac
http_response "tailscaled ${version} 运行中（PID：${pid}）@@${label}@@${url}@@${mark}"
