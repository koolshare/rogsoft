#!/bin/sh
D=/tmp/tailscale-monitor
bin=/koolshare/scripts/tailscale_monitor
umask 077
mkdir -p "$D" || exit 1
status() {
 curl -fsS --max-time 3 --noproxy '*' --unix-socket /var/run/tailscale/tailscaled.sock http://local-tailscaled.sock/localapi/v0/status
}
settings() {
 val=$(dbus get tailscale_monitor_selection)
 id=${val%:*}; mode=${val##*:}
 case "$mode" in passive|round|dual) ;; *) id=; mode=passive;; esac
}
alive() {
 pid=$(cat "$D/pid" 2>/dev/null) || return 1
 case "$pid" in ''|*[!0-9]*) return 1;; esac
 [ -r "/proc/$pid/cmdline" ] && [ "$(tr '\000' '\n' <"/proc/$pid/cmdline" | head -1)" = "$bin" ]
}
stop() {
 if alive; then
  kill "$pid" 2>/dev/null || :
  for t in 1 2 3; do alive || break; sleep 1; done
  if alive; then return 1; fi
 fi
 rm -f "$D/pid" "$D/peer" "$D/snapshot"
}
start() {
 [ -n "$id" ] && pidof tailscaled >/dev/null || { stop; return; }
 if alive && [ "$(cat "$D/peer")" = "$id" ]; then
  printf '%s\n' "$mode" >"$D/mode.new" && mv "$D/mode.new" "$D/mode"; return
 fi
 stop || return 1
 printf '%s\n' "$mode" >"$D/mode" && printf '%s\n' "$id" >"$D/peer" || return 1
 "$bin" "$id" </dev/null >"$D/log" 2>&1 3>&- 4>&- 5>&- 6>&- 7>&- 8>&- 9>&- &
 echo $! >"$D/pid"
 for t in 1 2 3; do alive && return 0; sleep 1; done
 return 1
}
settings
if [ "$1" = view ]; then
 if alive && [ -s "$D/snapshot" ]; then cat "$D/snapshot"; exit; fi
 st=$(status 2>/dev/null) || st='{}'
 printf '%s\n' "$st" | jq -c --arg id "$id" --arg mode "$mode" '{ID:$id,Mode:$mode,Ready:(.BackendState=="Running"),Self:.Self.HostName,Path:"unknown",Note:(if .BackendState!="Running" then "Tailscale 未就绪" elif $id!="" then "监控尚未就绪" else "" end),Peers:[.Peer[]? | {ID,Name:(.HostName//.DNSName)}]|sort_by(.Name)}'
 exit
fi
exec 6>"$D/ctl.lock"; flock -x 6 || exit 1
settings
case "$1" in
 stop) stop;;
 start) start;;
 set)
  case "$2" in *[!A-Za-z0-9_-]*) exit 1;; esac
  [ "${#2}" -le 80 ] || exit 1
  case "$3" in passive|round|dual) ;; *) exit 1;; esac
  if [ -n "$2" ] && [ "$id" != "$2" ]; then status | jq -e --arg id "$2" 'any(.Peer[]?; .ID==$id)' >/dev/null || exit 1; fi
  old=$val; id=$2; mode=$3
  if [ -z "$id" ]; then dbus remove tailscale_monitor_selection || :; else dbus set "tailscale_monitor_selection=$id:$mode" || exit 1; fi
  if ! start; then
   if [ -n "$old" ]; then dbus set "tailscale_monitor_selection=$old"; else dbus remove tailscale_monitor_selection; fi
   settings; start; exit 1
  fi;;
 *) exit 1;;
esac
