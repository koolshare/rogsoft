#!/bin/sh
. /koolshare/scripts/base.sh
# Keep the journal next to the installed files for same-filesystem renames.
set -e
umask 077
src=$(CDPATH= cd "$(dirname "$0")" && pwd)
root=/koolshare
tx=$root/.tailscale-upgrade
# The installed control script can change at the transaction boundary.
config_path() {
    if [ -x "$1/scripts/tailscale_config.sh" ]; then
        printf '%s' "$1/scripts/tailscale_config.sh"
    else
        printf '%s' "$1/scripts/tailscale_config"
    fi
}
cfg=$(config_path "$root")
statefile=$root/configs/tailscale/tailscaled.state
files='bin/tailscale.combined bin/tailscale bin/tailscaled
res/tailscale-monitor.js scripts/tailscale_monctl.sh scripts/tailscale_monitor scripts/tailscale_config.sh scripts/tailscale_json scripts/tailscale_mem scripts/tailscale_prefix scripts/tailscale_fettle.sh scripts/tailscale_tsnets.sh scripts/tailscale_status.sh scripts/tailscale_ncheck.sh
webs/Module_tailscale.asp res/icon-tailscale.png init.d/S96tailscale.sh init.d/N96tailscale.sh scripts/uninstall_tailscale.sh'
keys='tailscale_monitor_selection tailscale_mem_mode tailscale_lan_cidr tailscale_custom_routes tailscale_custom_prefixes tailscale_managed_routes tailscale_peer_relay tailscale_enable tailscale_version tailscale_accept_routes tailscale_advertise_routes tailscale_proxy_compat tailscale_exit_node tailscale_snat tailscale_snat_pending tailscale_ipv4 tailscale_ipv6 softcenter_module_tailscale_version softcenter_module_tailscale_install softcenter_module_tailscale_name softcenter_module_tailscale_title softcenter_module_tailscale_description'
fail() { echo_date "$*" >&2; exit 1; }
exists() { [ -e "$1" ] || [ -L "$1" ]; }
status_json() {
    curl -fsS --max-time 2 --noproxy '*' --unix-socket /var/run/tailscale/tailscaled.sock 'http://local-tailscaled.sock/localapi/v0/status?peers=false' 2>/dev/null
}
same_file() {
    if [ -L "$1" ] || [ -L "$2" ]; then
        [ -L "$1" ] && [ -L "$2" ] && [ "$(readlink "$1")" = "$(readlink "$2")" ]
    else
        [ -f "$2" ] && [ -x "$1" ] && [ -x "$2" ] && cmp -s "$1" "$2" && return 0
        [ -f "$2" ] && [ ! -x "$1" ] && [ ! -x "$2" ] && cmp -s "$1" "$2"
    fi
}
old_version=$(dbus get tailscale_version)
old_install=$(dbus get softcenter_module_tailscale_install)
# Both stock installers do their own cleanup after install.sh returns. On
# failure they can remove the old registration or the uninstall entry again.
center_caller() {
    local p=$PPID cmd parent found=
    while [ "$p" -gt 1 ] && [ -r "/proc/$p/status" ]; do
        cmd=$(tr '\0' '\n' < "/proc/$p/cmdline" | head -n 2)
        case "$cmd" in *ks_tar_install.sh*|*ks_app_install.sh*) found=$p;; esac
        parent=$(awk '/^PPid:/{print $2}' "/proc/$p/status")
        [ -n "$parent" ] && [ "$parent" != "$p" ] || break
        p=$parent
    done
    [ -z "$found" ] || printf '%s\n' "$found"
}
center_pid=$(center_caller)
repair_registration() {
    [ "$old_install" = 1 ] && [ -n "$old_version" ] && [ -x "$cfg" ] || return 0
    dbus set "softcenter_module_tailscale_version=$old_version"
    [ -n "$center_pid" ] || return 0
    local keeper=/tmp/.tailscale-registration.$$ stamp
    mkdir -m 700 "$keeper" || return 1
    cp -p "$root/scripts/uninstall_tailscale.sh" "$keeper/uninstall" || return 1
    stamp=$(awk '{print $22}' "/proc/$center_pid/stat" 2>/dev/null)
    (
        while [ -n "$stamp" ] && [ "$(awk '{print $22}' "/proc/$center_pid/stat" 2>/dev/null)" = "$stamp" ]; do sleep 1; done
        flock -x 8 || exit 1
        if [ -x "$cfg" ] && [ "$(dbus get tailscale_version)" = "$old_version" ]; then
            [ -f "$root/scripts/uninstall_tailscale.sh" ] || cp -p "$keeper/uninstall" "$root/scripts/uninstall_tailscale.sh"
            dbus set "softcenter_module_tailscale_version=$old_version"
            dbus set softcenter_module_tailscale_install=1
        fi
        rm -rf "$keeper"
    ) 8>/var/lock/tailscale-install.lock 9>&- </dev/null >/dev/null 2>&1 &
}

stop_service() {
    if pidof tailscaled >/dev/null; then
        "$cfg" stop 8>&- 9>&- || :
        if pidof tailscaled >/dev/null; then return 1; fi
    fi
}
start_checked() {
    local restore=$1 action=start worker i=0 sample st expected= previous oldid log=$tx/start.log
    previous=$(cat "$tx/backend")
    oldid=$(cat "$tx/node")
    # Old installers log through tee and can mask a daemon failure. Also
    # check the actual LocalAPI and the same authorized node when applicable.
    if [ "$restore" = new ]; then action=install_start; expected=$core_version; fi
    rm -f "$tx/start.result"
    (
        set +e
        if [ "$action" = start ]; then "$cfg" start 5>&-; else "$cfg" "$action" "$previous" 5>&-; fi
        echo "$?" >&5
    ) 5>"$tx/start.result" 8>&- 9>&- </dev/null >"$log" 2>&1 &
    worker=$!
    while [ "$i" -lt 50 ]; do
        if [ -s "$tx/start.result" ] && [ "$(cat "$tx/start.result")" != 0 ]; then
            return 1
        fi
        sample=$(status_json) || sample=
        st=$(printf '%s' "$sample" | "$ts_json" verify "$oldid" "$expected") || st=
        if [ -n "$st" ]; then
            case "$previous/$st" in
                NeedsLogin/NeedsLogin|NeedsMachineAuth/NeedsMachineAuth) return 0;;
                */Running|Starting/Starting|Stopped/Stopped)
                    # The worker may finish while we are querying LocalAPI.
                    # A nonempty result also includes nonzero exit codes.
                    if [ -s "$tx/start.result" ]; then
                        [ "$(cat "$tx/start.result")" = 0 ] || return 1
                        return 0
                    fi ;;
            esac
        fi
        sleep 1; i=$((i+1))
    done
    kill "$worker" 2>/dev/null || :
    return 1
}
restore_keys() {
    local k v
    for k in $keys; do
        # A journal created by the previous installer predates the route keys.
        case "$k" in tailscale_monitor_selection|tailscale_lan_cidr|tailscale_custom_*|tailscale_managed_routes)
            [ -f "$tx/db/$k" ] || continue ;;
        esac
        v=$(cat "$tx/db/$k") || return 1
        if [ -n "$v" ]; then dbus set "$k=$v" || return 1; else dbus remove "$k" || :; fi
    done
}
rollback() {
    local rel target oldcfg
    echo_date '安装未完成，正在恢复原文件及运行状态。'
    if [ -f "$tx/switched" ]; then
        if ! stop_service; then
            oldcfg=$(config_path "$tx/old")
            [ -x "$oldcfg" ] || return 1
            "$oldcfg" stop 8>&- 9>&- || :
            if pidof tailscaled >/dev/null; then return 1; fi
        fi
    fi
    while read -r rel; do
        target="$root/$rel"
        if exists "$tx/old/$rel"; then
            # Leave the backup intact until recovery has been verified.
            same_file "$tx/old/$rel" "$target" && continue
            rm -f "$tx/restore-item" || return 1
            if [ -L "$tx/old/$rel" ]; then cp -a "$tx/old/$rel" "$tx/restore-item" || return 1
            else ln "$tx/old/$rel" "$tx/restore-item" || cp -p "$tx/old/$rel" "$tx/restore-item" || return 1; fi
            mv -f "$tx/restore-item" "$target" || return 1
        elif [ -f "$tx/switched" ]; then
            rm -f "$target" || return 1
        fi
    done < "$tx/changes"
    if [ -f "$tx/switched" ]; then
        if [ -f "$tx/identity" ]; then
            cp -p "$tx/identity" "$statefile.restore" && mv -f "$statefile.restore" "$statefile" || return 1
        elif [ -f "$tx/no-identity" ]; then rm -f "$statefile" || return 1; fi
    fi
    cfg=$(config_path "$root")
    restore_keys || return 1
    if [ -f "$tx/running" ] && ! pidof tailscaled >/dev/null; then start_checked old || return 1; fi
    echo_date '原文件、节点身份和启停状态已恢复。'
    return 0
}
finish() {
    local rc=$?
    trap - EXIT HUP INT TERM
    set +e
    if [ -f "$tx/active" ]; then
        if rollback; then rm -rf "$tx"; else echo_date "恢复尚未完成，已保留 $tx，请重试安装。" >&2; fi
        rc=1
    elif [ -d "$tx" ]; then rm -rf "$tx"; fi
    if [ "$rc" != 0 ]; then repair_registration; fi
    exit "$rc"
}

# Use the candidate helper even during recovery of a previous upgrade.
# Some HND routers have a 64-bit kernel but run a 32-bit BusyBox.
# Use the kernel architecture, never userspace bitness or the .valid suffix.
core=$src/bin/tailscale.combined
ts_json=$src/scripts/tailscale_json
if grep -Fxq hnd "$src/.valid"; then
    case "$(uname -m)" in
        aarch64|arm64)
            core=$src/bin/tailscale.arm64
            ts_json=$src/scripts/tailscale_json.arm64
            ;;
        armv7*|armv8l) ;;
        *) fail '无法识别 HND 内核架构，保留当前安装。' ;;
    esac
fi
exec 8>/var/lock/tailscale-install.lock
flock -n 8 || { repair_registration; fail '已有 Tailscale 安装任务。'; }
exec 9>/var/lock/tailscale.lock
flock -n 9 || { repair_registration; fail 'Tailscale 正在修改配置，请稍后安装。'; }
[ ! -L "$tx" ] || fail '安装事务目录无效。'
if [ -d "$tx" ]; then
    [ -f "$tx/owned" ] || fail '发现未知的同名目录，已保留。'
    if [ -f "$tx/active" ]; then rollback || fail '上次安装未能恢复，已保留现场。'; fi
    rm -rf "$tx"
fi
mkdir -m 700 "$tx"
: > "$tx/owned"
trap finish EXIT
trap 'exit 1' HUP INT TERM
mkdir "$tx/new" "$tx/old" "$tx/db"
: > "$tx/changes"
[ -d /koolshare ] && [ -f /usr/bin/skipd ] || fail '需要 KoolCenter 固件。'
awk -v k="$(uname -r)" 'BEGIN{split(k,v,"."); exit !(v[1]>4 || (v[1]==4 && v[2]>=1))}' || fail '需要 Linux 4.1 或更新内核。'
plver=$(cat "$src/version")
case "$plver" in ''|*[!0-9A-Za-z._-]*) fail '插件版本无效。';; esac
local_tag=$(cat /koolshare/.valid 2>/dev/null) || local_tag=
case "$local_tag" in hnd_v7|hnd_v8) local_tag=hnd;; esac
if [ -n "$local_tag" ] && [ -s "$src/.valid" ]; then
    grep -Fxq "$local_tag" "$src/.valid" || fail '候选包的平台与本机不符。'
fi
source_file() {
    case "$1" in
        scripts/tailscale_json) printf '%s' "$ts_json" ;;
        bin/tailscale.combined) printf '%s' "$core" ;;
        scripts/uninstall_tailscale.sh) printf '%s' "$src/uninstall.sh" ;;
        *) printf '%s' "$src/$1" ;;
    esac
}
for rel in $files; do
    candidate=$(source_file "$rel")
    case "$rel" in
        bin/tailscale|bin/tailscaled) [ -L "$candidate" ] && [ "$(readlink "$candidate")" = tailscale.combined ] || fail "程序链接异常：$rel";;
        *) [ -s "$candidate" ] && [ -f "$candidate" ] && [ ! -L "$candidate" ] || fail "候选文件缺失：$rel";;
    esac
    case "$rel" in bin/*|scripts/*|init.d/*) [ -x "$candidate" ] || fail "候选文件不可执行：$rel";; esac
    target="$root/$rel"
    [ ! -d "$target" ] || fail "目标路径异常：$rel"
    if ! same_file "$candidate" "$target"; then echo "$rel" >> "$tx/changes"; fi
done
# The combined executable selects the CLI by argv[0].
ln -s "$core" "$tx/tailscale"
core_version=$("$tx/tailscale" version | head -n 1)
case "$core_version" in [0-9]*.[0-9]*.[0-9]*) ;; *) fail '候选核心无法在本机运行。';; esac
[ "$("$src/scripts/tailscale_config.sh" --install-check)" = ready ] || fail '候选脚本无法在本机运行。'
[ "$("$src/scripts/tailscale_prefix" 192.0.2.1)" = 192.0.2.1/32 ] || fail '候选网段校验工具无法在本机运行。'
"$src/scripts/tailscale_mem" info auto "" | "$ts_json" memcheck >/dev/null || fail '内存程序自检或 JSON 解析失败。'
required=0
while read -r rel; do
    candidate=$(source_file "$rel")
    if [ ! -L "$candidate" ]; then bytes=$(wc -c < "$candidate"); required=$((required+(bytes+1023)/1024+4)); fi
done < "$tx/changes"
available=$(df -Pk "$root" | awk 'END {print $4}')
[ "$available" -ge $((required+256)) ] || fail "暂存需约 ${required} KiB，另需预留 256 KiB。旧版保持可用。"
while read -r rel; do
    candidate=$(source_file "$rel")
    dir=${rel%/*}
    mkdir -p "$tx/new/$dir" "$tx/old/$dir"
    cp -a "$candidate" "$tx/new/$rel"
    same_file "$candidate" "$tx/new/$rel" || fail "候选文件写入校验失败：$rel"
    if exists "$root/$rel"; then
        if [ -L "$root/$rel" ]; then cp -a "$root/$rel" "$tx/old/$rel"
        else ln "$root/$rel" "$tx/old/$rel" || cp -p "$root/$rel" "$tx/old/$rel"; fi
    fi
done < "$tx/changes"
for name in config fettle ncheck status tsnets; do
    rel=scripts/tailscale_$name
    if exists "$root/$rel"; then
        [ ! -d "$root/$rel" ] || fail "旧脚本路径异常：$rel"
        mkdir -p "$tx/old/scripts"
        cp -a "$root/$rel" "$tx/old/$rel"
        echo "$rel" >> "$tx/changes"
    fi
done
# Retire only the transport files belonging to the former internal plugin.
for rel in scripts/tailscale_fec scripts/tailscale_fecctl.sh scripts/tailscale_fecnet.sh res/tailscale-fec.js; do
    if exists "$root/$rel"; then
        [ -f "$root/$rel" ] && [ ! -L "$root/$rel" ] || fail "旧加速文件路径异常：$rel"
        mkdir -p "$tx/old/${rel%/*}"
        ln "$root/$rel" "$tx/old/$rel" || cp -p "$root/$rel" "$tx/old/$rel"
        echo "$rel" >> "$tx/changes"
    fi
done
for k in $keys; do dbus get "$k" > "$tx/db/$k"; done
if [ -n "$old_version" ] && [ "$old_install" = 1 ] && [ ! -s "$tx/db/softcenter_module_tailscale_version" ]; then
    printf '%s' "$old_version" > "$tx/db/softcenter_module_tailscale_version"
fi
: > "$tx/backend"; : > "$tx/node"
if pidof tailscaled >/dev/null; then
    sample=$(status_json) || fail '原服务状态无法确认，保留当前安装。'
    printf '%s' "$sample" | "$ts_json" state > "$tx/backend"
    printf '%s' "$sample" | "$ts_json" node > "$tx/node"
    if [ "$(cat "$tx/backend")" = Running ] && [ -z "$(cat "$tx/db/tailscale_snat_pending")" ]; then
        # A running exit node can have newer SNAT preferences than its on-disk profile.
        curl -fsS --max-time 2 --noproxy '*' --unix-socket /var/run/tailscale/tailscaled.sock \
            http://local-tailscaled.sock/localapi/v0/prefs | "$ts_json" live_snat \
            > "$tx/live-snat" || fail '原服务的 SNAT 设置无法确认。'
    fi
    : > "$tx/running"
fi
: > "$tx/active"
if [ -f "$tx/running" ]; then stop_service || fail '原服务未停止。'; fi
if [ -x "$root/scripts/tailscale_fecctl.sh" ]; then "$root/scripts/tailscale_fecctl.sh" stop || fail '无法清理旧加速服务。'; fi
if [ -f "$statefile" ]; then cp -p "$statefile" "$tx/identity"; else : > "$tx/no-identity"; fi
: > "$tx/switched"
while read -r rel; do
    if exists "$tx/new/$rel"; then mv -f "$tx/new/$rel" "$root/$rel"; else rm -f "$root/$rel"; fi
done < "$tx/changes"
cfg=$root/scripts/tailscale_config.sh
for pair in accept_routes:1 advertise_routes:1 custom_routes:0 proxy_compat:1 exit_node:0 peer_relay:0; do
    k=tailscale_${pair%:*}
    [ -n "$(dbus get "$k")" ] || dbus set "$k=${pair#*:}"
done
if [ -s "$tx/live-snat" ]; then dbus set "tailscale_snat_pending=$(cat "$tx/live-snat")"; fi
"$cfg" route_init 8>&- 9>&- || fail '无法初始化宣告网段。'
"$cfg" snat_import 8>&- 9>&- || echo_date '现有 SNAT 偏好将在启用时重新读取。'
if [ -f "$tx/running" ]; then
    start_checked new || fail '新核心或新服务未通过启动和身份检查。'
fi
dbus set "tailscale_version=$plver"
dbus set "softcenter_module_tailscale_version=$plver"
dbus set softcenter_module_tailscale_name=tailscale
dbus set softcenter_module_tailscale_title=Tailscale
dbus set 'softcenter_module_tailscale_description=基于WireGuard协议的零配置内网穿透安全组网工具！'
dbus set softcenter_module_tailscale_install=1
mv "$tx/active" "$tx/committed"
for k in tailscale_kcp_enable tailscale_kcp_peer tailscale_kcp_transport tailscale_fec_enable tailscale_fec_peer; do dbus remove "$k" || :; done
echo_date "Tailscale $plver 安装完成。"
