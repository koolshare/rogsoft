#!/bin/sh

. /koolshare/scripts/base.sh
NEW_PATH=$(echo $PATH | sed 's/:\/opt\/bin//g' | sed 's/:\/opt\/sbin//g' | sed 's/:\/opt\/usr\/bin//g'| sed 's/:\/opt\/usr\/sbin//g')
export PATH="${NEW_PATH}"
eval "$(dbus export tailscale_)"
alias echo_date='echo 【$(TZ=UTC-8 date -R +%Y年%m月%d日\ %X)】:'
LOG_FILE=/tmp/upload/tailscale_log.txt
LOCK_FILE=/var/lock/tailscale.lock
PEER_RELAY_PORT=40000
web_request=0
: "${tailscale_proxy_compat:=1}"

run(){
	env -i PATH=${PATH} "$@"
}


set_lock(){
	web_request=1
	exec 9>"$LOCK_FILE"
	flock -n 9 || {
		http_response "$1"
		exit 1
	}
}

unset_lock(){
	[ "$web_request" = 0 ] || flock -u 9
}

daemon_prefs(){
	curl -fsS --noproxy '*' --max-time 2 --unix-socket /var/run/tailscale/tailscaled.sock \
		http://local-tailscaled.sock/localapi/v0/prefs 2>/dev/null || run tailscale debug prefs 2>/dev/null
}

# Read the daemon preferences once; the second flag detects an exit node
# enabled outside the plugin as well as one configured from this page.
snat_prefs(){
	local prefs
	prefs=$(daemon_prefs) || return 1
	printf '%s' "$prefs" | jq -er '
		select((.NoSNAT | type) == "boolean") |
		[if .NoSNAT then "0" else "1" end,
		 if any(.AdvertiseRoutes[]?; . == "0.0.0.0/0" or . == "::/0") then "1" else "0" end] | join(":")'
}

# Identify the firmware's IPv4 outbound NAT rules. Numeric listing works even
# on firmware whose iptables cannot pretty-print the FULLCONENAT extension.
snat_required(){
	if [ "$1" != 1 ]; then echo 0; return; fi
	local routes rules wan lan
	routes=$(ip -4 route show table main) || return 1
	rules=$(LC_ALL=C iptables -t nat -nvxL POSTROUTING) || return 1
	lan=$(nvram get lan_ifname)
	wan=$(printf '%s\n' "$routes" | awk '$1=="default" {for(i=2;i<NF;i++) if($i=="dev") print $(i+1)}')
	if [ -z "$wan" ]; then
		wan="$(nvram get wan0_gw_ifname) $(nvram get wan0_ifname) $(nvram get wan1_gw_ifname) $(nvram get wan1_ifname)"
	fi
	printf '%s\n' "$rules" | awk -v wan="$wan" -v lan="${lan:-br0}" -v routes="$routes" '
		BEGIN {
			n=split(wan, iface, /[[:space:]]+/)
			for(i=1;i<=n;i++) uplink[iface[i]]=1
			n=split(routes, line, "\n")
			for(i=1;i<=n;i++) {
				k=split(line[i], word, /[[:space:]]+/)
				for(j=2;j<k;j++) if(word[j]=="dev" && word[j+1]==lan) localnet[word[1]]=1
			}
		}
		$1=="Chain" && $2=="POSTROUTING" {header=1}
		$3 ~ /^(MASQUERADE|SNAT|FULLCONENAT)$/ && $4=="all" && $6=="*" &&
		($7 in uplink) && $7!="tailscale0" && $7!="lo" && $9=="0.0.0.0/0" &&
		($8=="0.0.0.0/0" || $8 ~ /^![0-9]/ || $8 in localnet) &&
		$0 !~ /tailscale_rule|mark match|match-set|ctstate/ {found=1}
		END {if (!header) exit 1; print found ? 0 : 1}'
}

# Only read the selected profile when the daemon is stopped or not logged in.
# Ignore inactive profiles. With no prior profile the plugin defaults to off.
offline_snat(){
	local state=/koolshare/configs/tailscale/tailscaled.state
	if [ ! -s "$state" ]; then echo 0; return; fi
	jq -er '
		(if .["_current-profile"] then .[(.["_current-profile"] | @base64d)]
		 elif has("_daemon") then ._daemon else null end) as $profile |
		if $profile == null and (.["_current-profile"] // "") != "" then error("missing selected profile")
		elif $profile == null then "0" else
			($profile | @base64d | fromjson | .NoSNAT) |
			if . == true then "0" elif . == false then "1" else error("missing NoSNAT") end
		end' "$state"
}

# A choice made while the daemon is stopped takes effect on the next start.
# Otherwise import the actual preference, including a previous exit node's.
initial_snat(){
	local pending live state=offline
	pending=$(dbus get tailscale_snat_pending)
	case "$pending" in 0|1) echo "$pending"; return ;; esac
	if pidof tailscaled >/dev/null; then
		state=$(/koolshare/scripts/tailscale_fettle.sh --status-json | jq -er '.BackendState') || return 1
	fi
	case "$state" in
		offline|NeedsLogin|NeedsMachineAuth) offline_snat ;;
		*) live=$(snat_prefs) && echo "${live%:*}" ;;
	esac
}

save_snat(){
	[ "$(dbus get tailscale_snat)" = "$1" ] || dbus set "tailscale_snat=$1"
}

import_snat(){
	local value
	value=$(initial_snat) && save_snat "$value"
}

set_live_snat(){
	local flag=false
	[ "$1" != 1 ] || flag=true
	run tailscale set "--snat-subnet-routes=$flag" >/dev/null 2>&1
}

# Return the observed or saved state to httpdb. Only apply the compulsory
# setting when an exit node lacks system WAN NAT; normal router mode is editable.
snat_result(){
	local action="$1" live current forced target mode exitnode
	exitnode=$(dbus get tailscale_exit_node)
	if pidof tailscaled >/dev/null; then
		mode=ready
		live=$(snat_prefs) || return 1
		current=${live%:*}
		[ "${live#*:}" != 1 ] || exitnode=1
	else
		if [ "$(dbus get tailscale_enable)" = 1 ]; then echo busy; return; fi
		mode=saved
		current=$(initial_snat) || return 1
	fi
	forced=$(snat_required "$exitnode") || return 1
	case "$action" in
		snat_status)
			if [ "$forced" = 1 ] && { [ "$current" != 1 ] || [ "$(dbus get tailscale_snat)" != 1 ]; }; then
				# Recheck under the writer's lock before correcting a stale setting.
				( flock -n 8 || { echo busy; exit 0; }; snat_result snat_refresh ) 8>"$LOCK_FILE"
			else
				printf '%s:%s:%s\n' "$mode" "$current" "$forced"
			fi
			return
			;;
		snat_on) target=1 ;;
		snat_off) target=0 ;;
		snat_refresh)
			if [ "$forced" != 1 ]; then printf '%s:%s:0\n' "$mode" "$current"; return; fi
			target=1
			;;
		*) return 1 ;;
	esac
	[ "$forced" != 1 ] || target=1
	if [ "$mode" = ready ]; then
		[ "$current" = "$target" ] || set_live_snat "$target" || return 1
		if ! save_snat "$target"; then
			[ "$current" = "$target" ] || set_live_snat "$current"
			return 1
		fi
	else
		# Keep an explicit offline choice until the daemon confirms it at startup.
		save_snat "$target" && dbus set "tailscale_snat_pending=$target" || return 1
	fi
	if [ "$forced" = 1 ] && [ "$current" != 1 ]; then
		echo_date "出口节点未检测到系统 IPv4 WAN NAT 规则，已强制开启 SNAT。" >> "$LOG_FILE"
	fi
	printf '%s:%s:%s\n' "$mode" "$target" "$forced"
}

close_in_five() {
	echo_date "插件将在5秒后自动关闭！！"
	local i=5
	while [ "$i" -gt 0 ]; do
		sleep 1
		echo_date $i
		i=$((i - 1))
	done
	stop_tailscale
	dbus set tailscale_enable=0
	sync
	echo_date "插件已关闭！！"
	echo_date =================================================================
	unset_lock
	exit
}

# Save the pre-plugin value in volatile storage for stop/uninstall. NAT hooks
# reuse the choice of the running daemon, even during a settings change.
configure_src_valid_mark() (
	local knob=/proc/sys/net/ipv4/conf/all/src_valid_mark
	local state=/var/run/tailscale-src-valid-mark current original target
	flock -x 6 || return 1
	if [ ! -e "$knob" ]; then
		[ "$1" != start ] || echo_date "当前内核未提供 src_valid_mark。"
		[ "$1" != apply ]
		return $?
	fi
	current=$(cat "$knob") || return 1
	case "$current" in 0|1) ;; *) return 1 ;; esac
	umask 077
	case "$1" in
		start)
			target=0
			[ "$tailscale_proxy_compat" != 0 ] || target=1
			printf '%s %s\n' "$current" "$target" > "$state" || return 1
			;;
		apply)
			local prior="" backup="$state.new.$$"
			original=$current
			if [ -f "$state" ]; then
				read -r original prior < "$state" || return 1
				case "$original:$prior" in 0:0|0:1|1:0|1:1) ;; *) return 1 ;; esac
			fi
			target=0
			[ "$2" != 0 ] || target=1
			printf '%s %s\n' "$original" "$target" > "$backup" || return 1
			if printf '%s\n' "$target" > "$knob" && [ "$(cat "$knob")" = "$target" ] &&
				mv -f "$backup" "$state"; then
				if dbus set "tailscale_proxy_compat=$2"; then return 0; fi
				if [ -n "$prior" ]; then printf '%s %s\n' "$original" "$prior" > "$state"; else rm -f "$state"; fi
			fi
			printf '%s\n' "$current" > "$knob"
			rm -f "$backup"
			return 1
			;;
		refresh|stop)
			[ -f "$state" ] || return 0
			read -r original target < "$state" || return 1
			case "$original:$target" in 0:0|0:1|1:0|1:1) ;; *) return 1 ;; esac
			if [ "$1" = stop ]; then
				# Respect a later change made by another administrator.
				[ "$current" = "$target" ] && target=$original || target=$current
			fi
			;;
		*) return 1 ;;
	esac
	if [ "$current" != "$target" ]; then
		printf '%s\n' "$target" > "$knob" || return 1
	fi
	case "$1" in
		start) echo_date "透明代理兼容模式已应用，src_valid_mark=$target。" ;;
		stop) rm -f "$state" ;;
	esac
) 6>/var/lock/tailscale-src-valid-mark.lock

# Accepting a subnet adds it to table 52. Prefer the firmware's main table
# only for on-link destinations of configured WAN interfaces (including PPP peers).
wan_link_prefixes() {
	local family=$1 devices=$2 lan=$3 routes
	routes=$(ip "-$family" route show table main) || return 1
	printf '%s\n' "$routes" | awk -v devices="$devices" -v lan="$lan" -v af="$family" '
		BEGIN { n=split(devices,a,/[[:space:]]+/); for(i=1;i<=n;i++) if(a[i]!="") wan[a[i]]=1 }
		{
			p=$1; dev=scope=""; via=down=0
			for(i=2;i<=NF;i++) {
				if($i=="dev") dev=$(i+1)
				if($i=="scope") scope=$(i+1)
				if($i=="via" || $i=="nexthop" || $i=="nhid" || $i=="encap" || $i=="from") via=1
				if($i=="linkdown") down=1
			}
			if(!(dev in wan) || dev==lan || dev=="br0" || dev=="tailscale0" || dev=="lo" || via || down || p ~ /\/0$/) next
			if(af==4) {
				# BusyBox omits scope/proto; a unicast dev-only route has no gateway.
				if(p !~ /^[0-9.]+(\/[0-9]+)?$/ || (scope!="" && scope!="link")) next
				split(p,octet,"[.]"); if(octet[1]==127 || octet[1]+0>=224) next
			} else {
				if(p !~ /^[[:xdigit:]:]+(\/[0-9]+)?$/ || p !~ /:/ || p ~ /^(ff|fe[89ab])/ || scope=="host") next
			}
			if(af==4) sub(/\/32$/,"",p); else sub(/\/128$/,"",p)
			if(!seen[p]++) print p
		}'
}

# Keep one receipt per rule we add. Serialize cron and NAT callbacks with stop.
wan_guard() (
	local action=$1 dir=/var/run/tailscale-wan-routes job=TailscaleWanRoutes
	local family prefix want rules key receipt devices lan unit pref bits rc=0
	[ "$action" = on ] || [ -d "$dir" ] || return 0
	flock -x 6 || return 1
	umask 077
	case "$action" in
		on)
			mkdir -p "$dir" || return 1
			cru a "$job" "* * * * * /koolshare/scripts/tailscale_config.sh wan_refresh" >/dev/null || return 1
			: > "$dir/enabled" || return 1 ;;
		off)
			[ -d "$dir" ] || return 0
			rm -f "$dir/enabled" || return 1 ;;
		refresh) [ -d "$dir" ] || return 0 ;;
		*) return 1 ;;
	esac
	if [ -f "$dir/enabled" ]; then
		lan=$(nvram get lan_ifname)
		devices=""
		for unit in 0 1; do
			devices="$devices $(nvram get wan${unit}_ifname) $(nvram get wan${unit}_gw_ifname) $(nvram get wan${unit}_pppoe_ifname)"
		done
	fi
	for family in 4 6; do
		want=""
		if [ -f "$dir/enabled" ]; then
			if [ "$family" = 4 ] || [ -e /proc/net/if_inet6 ]; then
				want=$(wan_link_prefixes "$family" "$devices" "$lan") || { rc=1; continue; }
			fi
		fi
		set -- "$dir/$family-"*
		[ -n "$want" ] || [ -f "$1" ] || continue
		if ! rules=$(LC_ALL=C ip "-$family" rule show 2>&1); then
			# Some ASUS kernels route IPv6 but have no IPv6 policy-rule API.
			# Fail normally if we have existing rules to reconcile.
			case "$family:$rules" in
				6:*"RTNETLINK answers: Address family not supported by protocol"*|6:*"RTNETLINK answers: Operation not supported"*)
					if [ ! -f "$1" ]; then
						if [ "$action" = on ]; then
							echo_date "固件不支持 IPv6 策略路由，已跳过 IPv6 WAN 直连网段保护。" >&2
						fi
						continue
					fi
					;;
			esac
			printf '%s\n' "$rules" >&2
			rc=1
			continue
		fi
		# Keep a separate preference per family. Old kernels cannot tag RPDB
		# rules with a protocol; deleting at another owner's pref is ambiguous.
		if [ -f "$dir/pref$family" ]; then
			read -r pref < "$dir/pref$family" || { rc=1; continue; }
		else
			pref=$(printf '%s\n' "$rules" | awk '
				{used[$1]=1}
				END {
					for(p=5269;p>5250;p--) if(!(p ":" in used)) { print p; exit }
					exit 1
				}') || { rc=1; continue; }
			printf '%s\n' "$pref" > "$dir/pref$family.new" && mv -f "$dir/pref$family.new" "$dir/pref$family" || { rc=1; continue; }
		fi
		rules=$(printf '%s\n' "$rules" | awk -v pref="$pref:" -v af="$family" '
			$1==pref && $2=="from" && $3=="all" && $4=="to" && ($6=="lookup" || $6=="table") && ($7=="main" || $7=="254") &&
					(NF==7 || (NF==9 && $8=="suppress_prefixlength")) {
				p=$5; if(af==4) sub(/\/32$/,"",p); else sub(/\/128$/,"",p); print p
			}')
		for prefix in $want; do
			printf '%s\n' "$rules" | grep -Fxq "$prefix" && continue
			key=$(printf '%s' "$prefix" | tr / _)
			receipt="$dir/$family-$key"
			# Record intent before changing the kernel so a killed worker can recover.
			printf '%s\n' "$prefix" > "$dir/adding" && mv -f "$dir/adding" "$receipt" || { rc=1; continue; }
			case "$prefix" in */*) bits=${prefix##*/} ;; *) [ "$family" = 4 ] && bits=32 || bits=128 ;; esac
			# On full iproute2 a stale rule must not fall back to a broader
			# main-table route while DHCP is replacing the WAN address.
			if ! ip "-$family" rule add priority "$pref" to "$prefix" lookup main suppress_prefixlength "$((bits-1))" 2>/dev/null &&
			   ! ip "-$family" rule add priority "$pref" to "$prefix" lookup main; then
				rm -f "$receipt"; rc=1
			fi
		done
		for receipt in "$dir/$family-"*; do
			[ -f "$receipt" ] || continue
			read -r prefix < "$receipt" || { rc=1; continue; }
			printf '%s\n' "$want" | grep -Fxq "$prefix" && continue
			if printf '%s\n' "$rules" | grep -Fxq "$prefix"; then
				ip "-$family" rule del priority "$pref" to "$prefix" lookup main || { rc=1; continue; }
			fi
			rm -f "$receipt" || rc=1
		done
	done
	if [ "$rc" = 0 ] && [ ! -f "$dir/enabled" ]; then
		rm -f "$dir/pref4" "$dir/pref6" "$dir/pref4.new" "$dir/pref6.new" "$dir/adding" &&
			cru d "$job" >/dev/null && rmdir "$dir" || return 1
	fi
	return "$rc"
) 6>/var/lock/tailscale-wan-routes.lock

stop_tailscale(){
	/koolshare/scripts/tailscale_monctl.sh stop || :
	# stop first
	local pid tries
	pid=$(pidof tailscaled)
	if [ -n "$pid" ]; then
		echo_date "关闭tailscaled进程！"
		kill $pid 2>/dev/null
		tries=20
		while [ -n "$(pidof tailscaled)" ] && [ "$tries" -gt 0 ]; do
			usleep 250000
			tries=$((tries - 1))
		done
		if [ -n "$(pidof tailscaled)" ]; then killall -9 tailscaled 2>/dev/null; fi
		tailscaled -cleanup >/dev/null 2>&1
	fi

	# Keep the two bounded log segments for troubleshooting after stop.
	dbus remove tailscale_ipv4
	dbus remove tailscale_ipv6

	wan_guard off || echo_date "清理 WAN 直连网段保护失败，将重试。"
	configure_src_valid_mark stop || echo_date "恢复 src_valid_mark 失败。"
	sync_fw_rules del
}

prefix_list() {
	/koolshare/scripts/tailscale_prefix "$1"
}

# Show the management address on the chip but advertise the network prefix.
# A DHCP bridge on an AP, repeater or AiMesh node can differ from NVRAM.
lan_address_cidr() {
	local dev configured live
	dev=$(nvram get lan_ifname)
	configured=$(nvram get lan_ipaddr)
	live=$(ip -o -4 addr show dev "${dev:-br0}" 2>/dev/null | awk -v pref="$configured" '
		$3=="inet" && / scope global/ && !/ secondary / {
			split($4,a,"/"); if (!first) first=$4
			if (a[1]==pref) chosen=$4
		} END {print (chosen ? chosen : first)}')
	if [ -n "$live" ]; then printf '%s\n' "$live"; return; fi
	local proto
	proto=$(nvram get lan_proto)
	if [ "$proto" = static ] ||
	   { [ "$proto" != dhcp ] && [ "$(nvram get sw_mode)" = 1 ] && [ "$(nvram get re_mode)" != 1 ]; }; then
		/koolshare/scripts/tailscale_prefix --lan "$configured" "$(nvram get lan_netmask)"
	fi
}

lan_prefix(){
	local cidr
	cidr=$(lan_address_cidr) && [ -n "$cidr" ] && prefix_list "$cidr"
}

route_init() {
	local cidr owned=-
	cidr=$(lan_address_cidr) || cidr=
	if [ "$cidr" != "$(dbus get tailscale_lan_cidr)" ]; then
		if [ -n "$cidr" ]; then dbus set "tailscale_lan_cidr=$cidr"; else dbus remove tailscale_lan_cidr; fi || return 1
	fi
	if [ -z "$(dbus get tailscale_managed_routes)" ]; then
		if [ "$(dbus get tailscale_advertise_routes)" = 1 ]; then
			[ -n "$cidr" ] || return 0
			owned=$(prefix_list "$cidr") || return 1
		fi
		dbus set "tailscale_managed_routes=$owned" || return 1
	fi
	return 0
}

# Keep the plugin-owned union separate from routes added directly via the CLI.
wanted_subnets() {
	local lan= custom= separator=
	if [ "$1" = 1 ]; then
		lan=$(lan_prefix) && [ -n "$lan" ] || return 1
	fi
	if [ "$2" = 1 ]; then
		custom=$3
		[ -n "$custom" ] || return 1
	fi
	[ -z "$lan" ] || [ -z "$custom" ] || separator=,
	prefix_list "$lan$separator$custom"
}

merge_subnets() {
	jq -nr --arg before "$1" --arg managed "$2" --arg wanted "$3" '
		def routes: split(",") | map(select(. != "" and . != "-"));
		((($before|routes) - ($managed|routes)) + ($wanted|routes)) | unique | join(",")'
}

# Only inspect the LAN bridge. A modem reached over a WAN interface is a
# valid use for a custom host route. Include secondary addresses and on-link
# subnets (including an IPv6 /64 with a separate /128 interface address).
lan_policy_prefixes() {
	local dev primary addr routes4 routes6
	dev=$(nvram get lan_ifname)
	dev=${dev:-br0}
	primary=$(lan_address_cidr) && [ -n "$primary" ] || return 1
	addr=$(ip -o addr show dev "$dev") || return 1
	routes4=$(ip -4 route show dev "$dev") || return 1
	routes6=
	if [ -r /proc/net/if_inet6 ]; then routes6=$(ip -6 route show dev "$dev") || return 1; fi
	{
		printf '%s\n' "$primary"
		printf '%s\n' "$addr" | awk '($3=="inet" || $3=="inet6") && / scope global/ {print $4}'
		printf '%s\n' "$routes4" "$routes6" | awk '
			$1 ~ /^[0-9a-fA-F:.]+\/[0-9]+$/ && $1 !~ /\/0$/ &&
			! / via / && ($0 ~ /scope link/ || $0 ~ /proto kernel/ || $0 ~ /proto ra/) {print $1}'
	} | awk 'NF && !seen[$1]++ {printf "%s%s",sep,$1;sep=","}'
}

check_custom_prefixes() {
	local list="$1" compare_lan="$3" lans result= code index prefix conflict msg
	if [ -z "$list" ]; then
		[ "$2" = required ] || return 0
		result=empty
	else
		case "$compare_lan" in
			0) set -- --custom-only "$list" ;;
			1) if lans=$(lan_policy_prefixes) && [ -n "$lans" ]; then
				set -- --custom "$lans" "$list"
			   else
				result=nolans
			   fi ;;
			*) result=invalid ;;
		esac
		if [ -z "$result" ] && result=$(/koolshare/scripts/tailscale_prefix "$@"); then
			printf '%s\n' "$result"; return 0
		fi
	fi
	IFS='|' read -r code index prefix conflict <<EOF
$result
EOF
	case "$code" in
		empty) msg="请先填写要宣告的自定义网段。" ;;
		nolans) msg="暂时无法确认实际 LAN 网段，请在 LAN 地址就绪后重试。" ;;
		default) msg="第 ${index} 项 $prefix 是默认路由，请使用互联网出口开关。" ;;
		scope) msg="第 ${index} 项 $prefix 超出允许的私有地址范围。" ;;
		width) msg="第 ${index} 项 $prefix 范围过大，IPv4 仅允许 /24～/32，IPv6 仅允许 /64～/128。" ;;
		overlap) msg="第 ${index} 项 $prefix 与本机 LAN 网段 $conflict 重叠，不能同时宣告。要只宣告该自定义网段，请取消勾选 LAN 网段。" ;;
		syntax) msg="第 ${index} 项不是有效的 IP 或 CIDR，请检查地址和掩码。" ;;
		*) msg="网段校验未完成，请检查插件文件并重试。" ;;
	esac
	echo_date "宣告设置未应用：$msg" >> "$LOG_FILE"
	printf 'route_rejected:%s\n' "$msg"
	return 1
}

validate_custom() {
	# A tagged, single argument also represents an intentionally empty list.
	case "$1" in list_*) check_custom_prefixes "${1#list_}" optional "$2" ;; *) echo invalid_routes; return 1 ;; esac
}

start_tailscale(){
	local upgrade_state="$1"
	# 0. prepare
	echo_date "开启Tailscale服务..."
	mkdir -p /koolshare/configs/tailscale
	local wanted routes existing custom="$tailscale_custom_prefixes" waits=0
	# Boot-time DHCP can arrive after the software-center startup hook.
	if [ "$tailscale_advertise_routes" = 1 ] && [ "$(nvram get lan_proto)" = dhcp ]; then
		while [ -z "$(lan_address_cidr)" ] && [ "$waits" -lt 15 ]; do
			waits=$((waits+1))
			sleep 1
		done
	fi
	route_init || return 1
	if [ "$tailscale_custom_routes" = 1 ]; then
		custom=$(check_custom_prefixes "$custom" required "${tailscale_advertise_routes:-0}") || return 1
	fi
	wanted=$(wanted_subnets "$tailscale_advertise_routes" "$tailscale_custom_routes" "$custom") || {
		echo_date "无法宣告网段，请检查 LAN 地址和自定义 IP/CIDR。"; return 1;
	}
	rm -f /tmp/upload/tailscale_up_log.txt

	set --
	case "$tailscale_port" in
		"") ;;
		*[!0-9]*) echo_date "UDP 端口必须为 1 到 65535"; return 1 ;;
		*) if [ "$tailscale_port" -ge 1 ] && [ "$tailscale_port" -le 65535 ]; then
			set -- "--port=$tailscale_port"
		else echo_date "UDP 端口必须为 1 到 65535"; return 1; fi ;;
	esac

	# Snapshot the previous daemon/profile before a fresh daemon can expose
	# its factory default. This also preserves a live command-line change.
	local snat
	snat=$(initial_snat) || { echo_date "无法读取已有 SNAT 设置。"; return 1; }
	# 1. stop first
	stop_tailscale >/dev/null 2>&1


	# 3. insert module
	local TU=$(lsmod |grep -w tun)
	local CM=$(lsmod | grep xt_comment)
	local OS=$(uname -r)
	if [ -z "${TU}" ];then
		echo_date "加载tun内核模块！"
		modprobe tun >/dev/null 2>&1
	fi
	if [ -z "${CM}" -a -f "/lib/modules/${OS}/kernel/net/netfilter/xt_comment.ko" ];then
		echo_date "加载xt_comment.ko内核模块！"
		insmod /lib/modules/${OS}/kernel/net/netfilter/xt_comment.ko >/dev/null 2>&1
	fi

	# 4. start tailscaled process
	echo_date "启动tailscaled进程..."
	run tailscaled -cleanup >/dev/null 2>&1
	rm -f /tmp/tailscaled.pid
	configure_src_valid_mark start || { echo_date "设置 src_valid_mark 失败。"; return 1; }
	# An existing daemon profile can restore RouteAll before the first CLI call.
	if [ "$tailscale_accept_routes" = 1 ] && ! wan_guard on; then
		wan_guard off
		configure_src_valid_mark stop
		echo_date "建立 WAN 直连网段保护失败，暂缓启动。"
		return 1
	fi
	# The plugin manages this knob for both modes, including changes made while running.
	# The launcher execs tailscaled; start-stop-daemon still tracks its real PID.
	local mem_mode="${tailscale_mem_mode:-auto}"
	case "$mem_mode" in auto|standard|low|tiny) ;; *) mem_mode=auto ;; esac
	run env TS_DEBUG_DISABLE_SRC_VALID_MARK=true start-stop-daemon --start --quiet \
		--make-pidfile --pidfile /tmp/tailscaled.pid --background \
		--startas /koolshare/scripts/tailscale_mem -- launch "$mem_mode" \
		--state=/koolshare/configs/tailscale/tailscaled.state "$@" 9>&-
	local TSPID
	local i=20
	until [ -n "$TSPID" ]; do
		i=$(($i - 1))
		TSPID=$(pidof tailscaled)
		if [ "$i" -lt 1 ]; then
			echo_date "tailscaled进程启动失败！"
			echo_date "关闭插件！"
			close_in_five
		fi
		usleep 250000
	done
	echo_date "tailscaled进程启动成功，pid：${TSPID}"

	# Wait for the LocalAPI to report a meaningful state. Daemon log text
	# and the private on-disk profile format change between releases.
	local state status tries=30
	while [ "$tries" -gt 0 ]; do
		status=$(/koolshare/scripts/tailscale_fettle.sh --status-json)
		state=$(printf '%s' "$status" | jq -r '.BackendState // empty')
		case "$state" in Running|Starting|Stopped|NeedsLogin|NeedsMachineAuth) break ;; esac
		tries=$((tries - 1))
		sleep 1
	done
	if [ "$tries" -eq 0 ]; then
		echo_date "本地 Tailscale 服务未就绪，请查看进程日志后重试。"
		return 1
	fi
	if [ "$state" = NeedsMachineAuth ]; then
		echo_date "请在 Tailscale 管理控制台批准此设备。"
	fi
	local accept=false advertise_exit=false
	existing=$(read_route_setting advertise_routes) || { echo_date "无法读取现有宣告网段。"; return 1; }
	routes=$(merge_subnets "$existing" "$(dbus get tailscale_managed_routes)" "$wanted") || return 1
	[ "$tailscale_accept_routes" = 1 ] && accept=true
	[ "$tailscale_exit_node" = 1 ] && advertise_exit=true
	set -- "--advertise-routes=$routes" "--accept-routes=$accept" "--advertise-exit-node=$advertise_exit"

	local forced flag=false
	forced=$(snat_required "$tailscale_exit_node") || { echo_date "无法读取系统 IPv4 WAN NAT 规则。"; return 1; }
	if [ "$forced" = 1 ]; then
		snat=1
		echo_date "已宣告互联网出口，但未检测到系统 IPv4 WAN NAT 规则，强制开启 SNAT。"
	fi
	[ "$snat" != 1 ] || flag=true
	set -- "$@" "--snat-subnet-routes=$flag"
	if [ "$state" = NeedsLogin ]; then
		[ "$upgrade_state" != Running ] || { echo_date "已授权节点意外要求重新登录。"; return 1; }
		run tailscale up "$@" --accept-dns=false >/dev/null 2>&1 9>&- &
		echo_date "等待 Tailscale 返回授权链接…"
		local auth_url="" prompted=0 ticks=0
		while [ "$ticks" -lt 720 ]; do
			kill -0 "$TSPID" 2>/dev/null || return 75
			status=$(/koolshare/scripts/tailscale_fettle.sh --status-json)
			state=$(printf '%s' "$status" | jq -r '.BackendState // empty')
			[ "$state" != Running ] || break
			if [ "$prompted" -eq 0 ]; then
				auth_url=$(printf '%s' "$status" | jq -r '.AuthURL // empty')
				if [ -n "$auth_url" ]; then
					echo_date "请访问以下链接进行授权："
					printf '%s\n' "$auth_url"
				elif [ "$state" = NeedsMachineAuth ]; then
					echo_date "请在 Tailscale 管理控制台批准此设备。"
				elif [ "$ticks" -lt 6 ]; then
					ticks=$((ticks + 1))
					sleep 5
					continue
				else
					echo_date "暂未取得授权链接，请查看页面的实时状态或进程日志。"
				fi
				echo XU6J03M6
				prompted=1
				# Allow a new web request to stop/reconfigure a pending login.
				unset_lock
			fi
			ticks=$((ticks + 1))
			sleep 5
		done
		if [ "$state" != Running ]; then
			echo_date "等待授权超时，请在插件页面重试。"
			return 1
		fi
		if [ "$web_request" = 1 ] && [ "$prompted" = 1 ]; then
			flock -n 9 || return 75
			kill -0 "$TSPID" 2>/dev/null || return 75
		fi
		echo_date "授权成功。"
	else
		if ! run tailscale set "$@"; then
			echo_date "应用子网路由及出口节点配置失败，请检查进程日志。"
			return 1
		fi
		if [ "$state" = Stopped ]; then run tailscale up --timeout=15s || return 1; fi
	fi

	if [ "$(read_route_setting advertise_routes || echo error)" != "$routes" ] ||
	   ! dbus set "tailscale_managed_routes=${wanted:--}"; then
		echo_date "宣告网段未通过核对，请检查 Tailscale 状态。"; return 1
	fi

	local relay_port=
	[ "$(dbus get tailscale_peer_relay)" != 1 ] || relay_port=$PEER_RELAY_PORT
	if ! configure_peer_relay "$relay_port"; then
		[ -n "$relay_port" ] && configure_peer_relay "" && dbus set tailscale_peer_relay=0 || return 1
		echo_date "Peer Relay 启用失败，本次已关闭中继。请检查 UDP $PEER_RELAY_PORT 是否被占用及 Tailnet 策略。"
	fi

	local applied
	applied=$(snat_prefs) && [ "${applied%:*}" = "$snat" ] && save_snat "$snat" || {
		echo_date "SNAT 设置未能确认或保存，请重新应用。"; return 1;
	}
	if [ -n "$(dbus get tailscale_snat_pending)" ]; then dbus remove tailscale_snat_pending; fi

	local IPV4="" IPV6=""
	tries=10
	while [ "$tries" -gt 0 ]; do
		status=$(/koolshare/scripts/tailscale_fettle.sh --status-json)
		IPV4=$(printf '%s' "$status" | jq -r '(.TailscaleIPs // [])[] | select(contains(":") | not)' | head -n1)
		IPV6=$(printf '%s' "$status" | jq -r '(.TailscaleIPs // [])[] | select(contains(":"))' | head -n1)
		if [ -n "$IPV4$IPV6" ]; then break; fi
		tries=$((tries - 1))
		sleep 1
	done
	tailscale_ipv4=$IPV4
	if [ -n "$IPV4" ]; then dbus set "tailscale_ipv4=$IPV4"; echo_date "分配到 IPv4 地址：$IPV4"; fi
	if [ -n "$IPV6" ]; then dbus set "tailscale_ipv6=$IPV6"; echo_date "分配到 IPv6 地址：$IPV6"; fi
	if [ -z "$IPV4$IPV6" ]; then echo_date "尚未分配地址，服务继续运行。"; fi
	if [ -n "$routes" ]; then echo_date "宣告网段：$routes，请在管理控制台确认路由授权。"; fi
	sync_fw_rules add || { echo_date "设置 Tailscale 防火墙规则失败。"; return 1; }
	/koolshare/scripts/tailscale_monctl.sh start || echo_date "连接观测未启动。"
	echo_date "Tailscale 插件启动完毕！"
}

# Use only the plugin's own NAT rules. FULLCONENAT on some QCA firmware
# also carries tailscale_rule and belongs to another plugin.
sync_nat_chain() {
	local chain="$1" desired="$2" before changes
	before=$(iptables -t nat -S "$chain") || return 1
	changes=$(printf '%s\n' "$before" | awk -v wanted="$desired" '
		BEGIN {n=split(wanted,lines,"\n"); for(i=1;i<=n;i++) keep[lines[i]]=1}
		/^-A / {
			gsub(/"/,"")
			peer=($0 ~ / --comment tailscale_peerapi -j ACCEPT$/)
			dnat=($0 ~ / --comment tailscale_rule -j DNAT /)
			if (!peer && !dnat && $0 !~ / --comment tailscale_rule -j MASQUERADE$/) next
			if (dnat) seen_dnat=1
			if (!keep[$0] || kept[$0] || (peer && seen_dnat)) {
				line=$0; sub(/^-A /,"-D ",line); print line
			} else kept[$0]=1
		}
		END { for(i=1;i<=n;i++) {
			line=lines[i]
			if (line=="" || kept[line]) continue
			if(line ~ / --comment tailscale_peerapi /) sub(/^-A PREROUTING /,"-I PREROUTING 1 ",line)
			print line
		}}') || return 1
	[ -n "$changes" ] || return 0
	printf '*nat\n%s\nCOMMIT\n' "$changes" | iptables-restore --noflush
}

# Generate just the exception while PeerAPI is available. Until then leave
# other local ports alone and map only the configured HTTP(S) ports.
nat_prerouting_rules() {
	local ip="$1" lan="$2" key port ports= tries="${3:-10}"
	[ -n "$ip" ] && [ -n "$lan" ] || return 0
	while :; do
		port=$(/koolshare/scripts/tailscale_fettle.sh --status-json | jq -r --arg ip "$ip" '
		first(.Self.PeerAPIURL[]? | select(startswith("http://" + $ip + ":")) | split(":")[-1]) // empty')
		[ -z "$port" ] && [ "$tries" -gt 1 ] || break
		tries=$((tries-1))
		sleep 1
	done
	case "$port" in ''|*[!0-9]*) ;; *)
		if [ "$port" -ge 1 ] && [ "$port" -le 65535 ]; then
			echo "-A PREROUTING -d $ip/32 -i tailscale0 -p tcp -m tcp --dport $port -m comment --comment tailscale_peerapi -j ACCEPT"
			echo "-A PREROUTING -d $ip/32 -m comment --comment tailscale_rule -j DNAT --to-destination $lan"
			return 0
		fi ;;
	esac
	for key in http_lanport https_lanport; do
		port=$(nvram get "$key")
		case "$port" in ''|*[!0-9]*) continue ;; esac
		case " $ports " in *" $port "*) continue ;; esac
		ports="$ports $port"
		echo "-A PREROUTING -d $ip/32 -i tailscale0 -p tcp -m tcp --dport $port -m comment --comment tailscale_rule -j DNAT --to-destination $lan"
	done
}

# Tailscale restores its own high fwmark bits for reverse-path filtering.
# With src_valid_mark enabled, 0x7 also takes part in the reverse lookup.
# Route known peer and LAN destinations normally ahead of local table 310.
set_proxy_routes(){
	local exitnode="$1" lan_cidr old_lan state=/tmp/tailscale-tproxy-lan
	old_lan=$(cat "$state" 2>/dev/null)
	lan_cidr=$(lan_prefix)
	while ip -4 rule del pref 18 to 100.64.0.0/10 fwmark 7 table 52 2>/dev/null; do :; done
	for prefix in "$old_lan" "$lan_cidr"; do
		case "$prefix" in ''|*[!0-9./]*) continue ;; esac
		while ip -4 rule del pref 18 to "$prefix" fwmark 7 table main 2>/dev/null; do :; done
	done
	rm -f "$state"
	if [ "$exitnode" = 1 ]; then
		ip -4 rule add pref 18 to 100.64.0.0/10 fwmark 7 table 52 || return 1
		if [ -n "$lan_cidr" ]; then
			ip -4 rule add pref 18 to "$lan_cidr" fwmark 7 table main || return 1
			printf '%s\n' "$lan_cidr" > "$state"
		fi
	fi
}

repair_proxy_routes() {
	local exitnode="$1" lan old rules prefix table
	old=$(cat /tmp/tailscale-tproxy-lan 2>/dev/null)
	rules=$(ip -4 rule show) || return 1
	if [ "$exitnode" != 1 ]; then
		if [ -n "$old" ] || printf '%s\n' "$rules" | grep -q '^18:.*to 100\.64\.0\.0/10 fwmark 0x7 lookup 52$'; then
			set_proxy_routes 0 || return 1
		fi
		return 0
	fi
	lan=$(lan_prefix)
	if [ "$old" != "$lan" ]; then set_proxy_routes 1; return $?; fi
	for prefix in 100.64.0.0/10 "$lan"; do
		[ -n "$prefix" ] || continue
		table=52
		[ "$prefix" != "$lan" ] || table=main
		printf '%s\n' "$rules" | awk -v p="$prefix" -v t="$table" '$1=="18:" && $4=="to" && $5==p && $6=="fwmark" && $7=="0x7" && $8=="lookup" && $9==t {ok=1} END{exit !ok}' ||
			ip -4 rule add pref 18 to "$prefix" fwmark 7 table "$table" || return 1
	done
	return 0
}

# Change the exit advertisement and its return routes under the same firewall
# lock as NAT reload. The CLI preserves other advertised subnet routes.
set_live_exit() (
	local target="$1" before oldexit oldsnat forced snat flag=false
	flock -x 7 || return 1
	before=$(snat_prefs) || return 1
	oldsnat=${before%:*}
	oldexit=${before#*:}
	forced=$(snat_required "$target") || return 1
	snat=$oldsnat
	[ "$target" != 1 ] || flag=true
	set -- "--advertise-exit-node=$flag"
	if [ "$forced" = 1 ]; then
		snat=1
		set -- "$@" --snat-subnet-routes=true
	fi
	run tailscale set "$@" >/dev/null 2>&1 || return 1
	if [ "$(snat_prefs)" = "$snat:$target" ] && set_proxy_routes "$target" &&
		save_snat "$snat" && dbus set "tailscale_exit_node=$target"; then
		if [ "$forced" = 1 ] && [ "$oldsnat" = 0 ]; then
			echo_date "出口节点未检测到系统 IPv4 WAN NAT 规则，已强制开启 SNAT。" >> "$LOG_FILE"
		fi
		printf 'exit:%s:%s:%s\n' "$target" "$snat" "$forced"
		return 0
	fi
	flag=false
	[ "$oldexit" != 1 ] || flag=true
	set -- "--advertise-exit-node=$flag"
	if [ "$oldsnat" != "$snat" ]; then set -- "$@" --snat-subnet-routes=false; fi
	run tailscale set "$@" >/dev/null 2>&1
	set_proxy_routes "$oldexit"
	save_snat "$oldsnat"
	return 1
) 7>/var/lock/tailscale-firewall.lock

# Return the value accepted by the corresponding CLI flag. The CLI maintains
# the default exit routes separately when only --advertise-routes is changed.
read_route_setting(){
	local prefs
	prefs=$(daemon_prefs) || return 1
	local result
	result=$(printf '%s' "$prefs" | jq -er --arg name "$1" '
		if $name == "accept_routes" then
			.RouteAll | select(type == "boolean") | tostring
		else
			(.AdvertiseRoutes // []) | map(select(. != "0.0.0.0/0" and . != "::/0")) | sort | join(",")
		end') || return 1
	if [ "$1" = accept_routes ]; then printf '%s\n' "$result"; else prefix_list "$result"; fi
}

set_live_subnets() {
	local name="$1" value="$2" arg="$3" lan custom entries oldflag oldentries managed wanted before target
	route_init || return 1
	lan=$(dbus get tailscale_advertise_routes)
	custom=$(dbus get tailscale_custom_routes)
	oldentries=$(dbus get tailscale_custom_prefixes)
	entries=$oldentries
	case "$name" in
		advertise_routes) oldflag=$lan; lan=$value ;;
		custom_routes)
			oldflag=$custom; custom=$value
			if [ "$value" = 1 ]; then
				case "$arg" in list_*) entries=${arg#list_} ;; *) echo invalid_routes; return ;; esac
			fi ;;
		*) return 1 ;;
	esac
	if [ "$lan" = 1 ] && [ -z "$(dbus get tailscale_lan_cidr)" ]; then echo no_lan; return; fi
	if [ "$custom" = 1 ]; then
		entries=$(check_custom_prefixes "$entries" required "${lan:-0}") || { printf '%s\n' "$entries"; return; }
	fi
	wanted=$(wanted_subnets "$lan" "$custom" "$entries") || { echo invalid_routes; return; }
	managed=$(dbus get tailscale_managed_routes)
	before=$(read_route_setting advertise_routes) || return 1
	target=$(merge_subnets "$before" "$managed" "$wanted") || return 1
	if [ "$target" != "$before" ]; then
		run tailscale set "--advertise-routes=$target" >/dev/null 2>&1 || return 1
	fi
	if [ "$(read_route_setting advertise_routes || echo error)" = "$target" ] &&
		{ [ "$entries" = "$oldentries" ] || dbus set "tailscale_custom_prefixes=$entries"; } &&
		dbus set "tailscale_$name=$value" && dbus set "tailscale_managed_routes=${wanted:--}"; then
		if [ "$name" = custom_routes ]; then printf 'custom_routes:%s:%s\n' "$value" "$entries"
		else printf '%s:%s\n' "$name" "$value"; fi
		return 0
	fi
	[ "$before" = "$target" ] || run tailscale set "--advertise-routes=$before" >/dev/null 2>&1
	dbus set "tailscale_$name=$oldflag"
	dbus set "tailscale_custom_prefixes=$oldentries"
	dbus set "tailscale_managed_routes=$managed"
	return 1
}

set_live_accept_routes() {
	local value="$1" before target=false
	before=$(read_route_setting accept_routes) || return 1
	if [ "$value" = 1 ]; then
		target=true
		if ! wan_guard on; then
			[ "$before" = true ] || wan_guard off
			return 1
		fi
	fi
	if { [ "$before" = "$target" ] || run tailscale set "--accept-routes=$target" >/dev/null 2>&1; } &&
	   [ "$(read_route_setting accept_routes)" = "$target" ] &&
	   { [ "$value" = 1 ] || wan_guard off; } &&
	   dbus set "tailscale_accept_routes=$value"; then
		printf 'accept_routes:%s\n' "$value"; return 0
	fi
	# Restore protection before re-enabling RouteAll. Leave protection in place
	# if the daemon cannot confirm that it has stopped accepting routes.
	if [ "$before" = true ]; then
		wan_guard on && { [ "$(read_route_setting accept_routes)" = true ] ||
			run tailscale set --accept-routes=true >/dev/null 2>&1; }
	else
		if [ "$(read_route_setting accept_routes)" != false ]; then
			run tailscale set --accept-routes=false >/dev/null 2>&1
		fi
		[ "$(read_route_setting accept_routes)" = false ] && wan_guard off
	fi
	return 1
}

# Only these INPUT rules belong to the IPv4/IPv6 checkboxes. Leave FORWARD,
# other plugins, and Tailscale's own chains alone when changing either family.
network_input_rules(){
	local rules
	rules=$("$1" -t filter -S INPUT) || return 1
	printf '%s\n' "$rules" | awk '
		{ gsub(/"tailscale_rule"/, "tailscale_rule") }
		/^-A INPUT / && / --comment tailscale_rule / && / -j (ACCEPT|DROP)$/ &&
		(/ -i tailscale0 / || (/ -p udp / && / --dport [0-9]+ /)) { print }'
}

# Commit removals and insertions together. Insert in reverse order to retain
# the ordering of the supplied rules at the head of INPUT.
replace_filter_rules(){
	{
		echo '*filter'
		printf '%s\n' "$2" | sed -n 's/^-A /-D /p'
		printf '%s\n' "$3" | awk -v chain="${4:-INPUT}" 'NF {sub("^-A " chain " ","-I " chain " 1 "); line[++n]=$0}
			END {for (i=n;i>0;i--) print line[i]}'
		echo COMMIT
	} | "$1-restore" --noflush
}

# All callers hold the firewall lock. Read current sockets rather than assuming
# a fixed port or the same port on IPv4 and IPv6.
apply_network_input(){
	local family="$1" value="$2" tool=iptables target=ACCEPT before sockets ports desired actual port
	[ "$family" != ipv6 ] || tool=ip6tables
	[ "$value" != 0 ] || target=DROP
	before=$(network_input_rules "$tool") || return 1
	sockets=$(netstat -lnup 2>/dev/null) || return 1
	ports=$(printf '%s\n' "$sockets" | awk -v family="$family" '
		$1 ~ /^udp6?$/ && $NF ~ /^[0-9]+\/tailscaled$/ {
			addr=$4
			if (family=="ipv4" && sub(/^0\.0\.0\.0:/,"",addr) ||
			    family=="ipv6" && sub(/^(:::|\[::\]:)/,"",addr)) {
				if (addr ~ /^[0-9]+$/ && addr>0 && addr+0<=65535) print addr
			}
		}' | sort -nu)
	# During NAT reload tailscaled also opens short-lived STUN sockets. Its
	# own INPUT chain identifies the WireGuard port; retain the active relay
	# listener as well. Fall back to the socket list on manual netfilter setups.
	local direct
	direct=$("$tool" -t filter -S ts-input 2>/dev/null | awk '
		/ -p udp / && / -j ACCEPT$/ { for(i=1;i<NF;i++) if($i=="--dport" && $(i+1) ~ /^[0-9]+$/) print $(i+1) }')
	if [ -n "$direct" ]; then
		ports=$( { printf '%s\n' "$direct"; printf '%s\n' "$ports" | grep -x "$PEER_RELAY_PORT"; } | sort -nu)
	fi
	desired=$(
		for port in $ports; do
			printf '%s\n' "-A INPUT -p udp -m udp --dport $port -m comment --comment tailscale_rule -j $target"
		done
		if ip link show dev tailscale0 >/dev/null 2>&1; then
			printf '%s\n' "-A INPUT -i tailscale0 -m comment --comment tailscale_rule -j $target"
		fi
	)
	if [ "$3" = live ] && [ -z "$desired" ]; then return 1; fi
	local head count
	count=$(printf '%s\n' "$desired" | awk 'NF {n++} END{print n+0}')
	head=$("$tool" -t filter -S INPUT | sed -n '/^-A /{s/"tailscale_rule"/tailscale_rule/g;p;}' | head -n "$count")
	if [ "$before" != "$desired" ] || [ "$head" != "$desired" ]; then
		replace_filter_rules "$tool" "$before" "$desired" || return 1
	fi
	if actual=$(network_input_rules "$tool") && [ "$actual" = "$desired" ]; then
		if [ "$3" != live ] || dbus set "tailscale_${family}_enable=$value"; then return 0; fi
	fi
	# The table commit succeeded; undo it if verification or persistence failed.
	actual=$(network_input_rules "$tool") || actual=$desired
	replace_filter_rules "$tool" "$actual" "$before" || logger "tailscale: 无法恢复 $family INPUT 规则"
	return 1
}

relay_status(){
	curl -fsS --noproxy '*' --max-time 2 --unix-socket /var/run/tailscale/tailscaled.sock \
		http://local-tailscaled.sock/localapi/v0/debug-peer-relay-sessions
}

# An empty port disables the server; port zero asks upstream to bind a random port.
configure_peer_relay(){
	local port="$1" i=0 seen sockets
	if [ -n "$port" ]; then
		seen=$(relay_status | jq -er '(.UDPPort // "off") | tostring') || return 1
		if [ "$seen" != "$port" ]; then
			sockets=$(netstat -lnu) || return 1
			# A WireGuard listener may itself use SO_REUSEPORT. Sharing its
			# port with relay sockets can split packets between the protocols.
			if printf '%s\n' "$sockets" | awk -v p="$port" '$1 ~ /^udp6?$/ && $4 ~ (":" p "$"){found=1} END{exit !found}'; then return 1; fi
		fi
	fi
	run tailscale set "--relay-server-port=$port" >&2 || return 1
	while [ "$i" -lt 8 ]; do
		seen=$(relay_status | jq -er 'if has("UDPPort") then (.UDPPort // "off" | tostring) else empty end') || seen=unknown
		[ "$seen" != "${port:-off}" ] || return 0
		i=$((i+1))
		usleep 200000
	done
	return 1
}

refresh_relay_input(){
	apply_network_input ipv4 "$(dbus get tailscale_ipv4_enable)" || return 1
	if ip6tables -t filter -S INPUT >/dev/null 2>&1; then
		apply_network_input ipv6 "$(dbus get tailscale_ipv6_enable)" || return 1
	fi
}

set_live_relay() (
	local value="$1" port= old
	flock -x 7 || return 1
	old=$(daemon_prefs | jq -er 'if has("ControlURL") then (.RelayServerPort // "off" | tostring) else empty end') || return 1
	[ "$old" != off ] || old=
	[ "$value" != 1 ] || port=$PEER_RELAY_PORT
	if configure_peer_relay "$port" && refresh_relay_input && dbus set "tailscale_peer_relay=$value"; then
		printf 'relay:%s\n' "$value"
		return 0
	fi
	configure_peer_relay "$old" && refresh_relay_input || logger 'tailscale: Peer Relay 切换失败，恢复监听或入站规则失败'
	return 1
) 7>/var/lock/tailscale-firewall.lock

set_live_network() (
	flock -x 7 || return 1
	if apply_network_input "$1" "$2" live; then printf '%s:%s\n' "$1" "$2"; else return 1; fi
) 7>/var/lock/tailscale-firewall.lock

live_setting(){
	if [ "$(dbus get tailscale_enable)" != 1 ] || ! pidof tailscaled >/dev/null; then echo stopped; return; fi
	local value=0
	case "$1" in *_on) value=1 ;; esac
	case "$1" in
		ipv4_on|ipv4_off|ipv6_on|ipv6_off) set_live_network "${1%_*}" "$value" ;;
		accept_routes_on|accept_routes_off) set_live_accept_routes "$value" ;;
		advertise_routes_on|advertise_routes_off|custom_routes_on|custom_routes_off)
			set_live_subnets "${1%_*}" "$value" "$2"
			;;
		relay_on|relay_off) set_live_relay "$value" ;;
		exit_on|exit_off) set_live_exit "$value" ;;
		compat_on|compat_off)
			[ -e /proc/sys/net/ipv4/conf/all/src_valid_mark ] || { echo unsupported; return; }
			configure_src_valid_mark apply "$value" && printf 'compat:%s\n' "$value"
			;;
	esac
}

# Remove only rules installed by this plugin in the original built-in chains.
clear_plugin_rules(){
	local tool="$1" table="$2" chain="$3"
	"$tool" -t "$table" -S "$chain" 2>/dev/null | while read -r op name args; do
		[ "$op" = -A ] || continue
		case " $args " in
			*" --comment tailscale_peerapi "*|*" --comment tailscale_rule "*) ;;
			*) continue ;;
		esac
		if [ "$table" = nat ]; then
			case " $args " in
				*" -j DNAT "*|*" -j MASQUERADE "*|*" --comment tailscale_peerapi "*) ;;
				*) continue ;;
			esac
		fi
		# The plugin uses only single-word arguments for these rules.
		( set -f; "$tool" -t "$table" -D "$name" $args ) || return 1
	done
}

# Keep the active fancyss UDP/443 policy ahead of Tailscale forwarding.
add_tunnel_forward(){
	local tool="$1" policy="$2" device="$3" enabled="$4" target=ACCEPT before desired owned head n
	before=$("$tool" -t filter -S FORWARD) || return 1
	before=$(printf '%s\n' "$before" | sed -n '/^-A /{s/"tailscale_rule"/tailscale_rule/g;p;}')
	if "$tool" -t filter -S ts-forward >/dev/null 2>&1; then target=ts-forward; fi
	desired=$(
		if [ "$enabled" = 1 ] && "$tool" -t filter -C FORWARD -p udp --dport 443 -j "$policy" 2>/dev/null; then
			echo "-A FORWARD -i $device -p udp -m udp --dport 443 -m comment --comment tailscale_rule -j $policy"
		fi
		echo "-A FORWARD -i $device -m comment --comment tailscale_rule -j $target"
	)
	owned=$(printf '%s\n' "$before" | grep -F ' --comment tailscale_rule ' || :)
	n=$(printf '%s\n' "$desired" | wc -l)
	head=$(printf '%s\n' "$before" | head -n "$n")
	[ "$owned" != "$desired" ] || [ "$head" != "$desired" ] || return 0
	replace_filter_rules "$tool" "$owned" "$desired" FORWARD
}

# Clamp only forwarded TCP handshakes. Keep the path MTU decision in the kernel
# so link MTU changes require no new rule or per-peer probing.
sync_mss_rules(){
	local action="$1" tool direction
	for tool in iptables ip6tables; do
		if [ "$tool" = ip6tables ] && ! "$tool" -t mangle -S FORWARD >/dev/null 2>&1; then
			continue
		fi
		for direction in -i -o; do
			set -- "$direction" tailscale0 -p tcp --tcp-flags SYN,RST SYN -m comment --comment tailscale_mss -j TCPMSS --clamp-mss-to-pmtu
			if [ "$action" = del ]; then
				while "$tool" -t mangle -C FORWARD "$@" >/dev/null 2>&1; do
					"$tool" -t mangle -D FORWARD "$@" || return 1
				done
			elif ! "$tool" -t mangle -C FORWARD "$@" >/dev/null 2>&1; then
				"$tool" -t mangle -I FORWARD 1 "$@" || { echo_date "设置 ${tool} Tailscale TCP MSS 钳制失败。"; return 1; }
			fi
		done
	done
	return 0
}

sync_fw_rules() (
	local tool chain
	if [ "$1" = refresh ]; then
		flock -n 7 || return 75
		add_fw_rules 1
		return $?
	fi
	flock -x 7 || return 1
	if [ "$1" = del ]; then sync_mss_rules del || return 1; fi
	for chain in PREROUTING POSTROUTING; do
		clear_plugin_rules iptables nat "$chain" || return 1
	done
	for tool in iptables ip6tables; do
		if [ "$1" != add ]; then clear_plugin_rules "$tool" filter INPUT || return 1; fi
		clear_plugin_rules "$tool" filter FORWARD || return 1
	done
	if [ "$1" = add ]; then add_fw_rules; else set_proxy_routes 0; fi
) 7>/var/lock/tailscale-firewall.lock

# Asuswrt can flush the daemon's chains as well as the plugin's rules.
# Ask tailscaled to rebuild its own mark/SNAT policy; never invent its marks.
daemon_hooks_ok() {
	local tool="$1"
	"$tool" -C INPUT -j ts-input 2>/dev/null &&
	"$tool" -C FORWARD -j ts-forward 2>/dev/null &&
	"$tool" -S ts-forward 2>/dev/null | grep -q ' -j MARK ' &&
	"$tool" -S ts-input 2>/dev/null | grep -q '^-A '
}

daemon_nat_ok() {
	"$1" -t nat -C POSTROUTING -j ts-postrouting 2>/dev/null || return 1
	[ "$2" != false ] || "$1" -t nat -S ts-postrouting 2>/dev/null | grep -q ' -j MASQUERADE'
}

set_daemon_filter_mode() {
	curl -fsS --max-time 5 --noproxy '*' --unix-socket /var/run/tailscale/tailscaled.sock \
		-X PATCH -H 'Content-Type: application/json' -d "{\"NetfilterModeSet\":true,\"NetfilterMode\":$1}" \
		http://local-tailscaled.sock/localapi/v0/prefs >/dev/null
}

ensure_daemon_filter() {
	local prefs mode kind nosnat pending pid seen state=/var/run/tailscale-netfilter-v6 v6=0 nat6=0
	prefs=$(daemon_prefs) || return 1
	mode=$(printf '%s' "$prefs" | jq -er '.NetfilterMode') || return 1
	kind=$(printf '%s' "$prefs" | jq -r '.NetfilterKind // ""')
	pending=$(dbus get tailscale_netfilter_restore)
	case "$kind:$mode:$pending" in nftables:*|*:1:*|*:0:) return 0 ;; esac
	nosnat=$(printf '%s' "$prefs" | jq -r '.NoSNAT')
	pid=$(pidof tailscaled)
	seen=$(cat "$state" 2>/dev/null)
	# IPv6 NAT is optional on these kernels. Remember only hooks the daemon
	# actually installed during this process lifetime.
	ip6tables -C FORWARD -j ts-forward 2>/dev/null && v6=1
	ip6tables -t nat -C POSTROUTING -j ts-postrouting 2>/dev/null && nat6=1
	case "$seen" in "$pid 1 "*) v6=1 ;; esac
	case "$seen" in "$pid "*' 1') nat6=1 ;; esac
	if [ "$mode" = 2 ] && daemon_hooks_ok iptables && daemon_nat_ok iptables "$nosnat" &&
	   { [ "$v6" = 0 ] || daemon_hooks_ok ip6tables; } &&
	   { [ "$nat6" = 0 ] || daemon_nat_ok ip6tables true; }; then
		[ "$seen" = "$pid $v6 $nat6" ] || printf '%s %s %s\n' "$pid" "$v6" "$nat6" > "$state"
		[ -z "$pending" ] || dbus remove tailscale_netfilter_restore
		return 0
	fi
	[ "$mode" = 2 ] || [ "$pending" = 2 ] || return 0
	/koolshare/scripts/tailscale_fettle.sh --status-json | jq -e '.BackendState=="Running"' >/dev/null || return 1
	# Remember the intended mode before the brief transition, including
	# across a power loss. These masked patches change only NetfilterMode.
	dbus set tailscale_netfilter_restore=2 || return 1
	if [ "$mode" = 2 ]; then set_daemon_filter_mode 0 || :; fi
	set_daemon_filter_mode 2 || return 1
	daemon_hooks_ok iptables && daemon_nat_ok iptables "$nosnat" || return 1
	[ "$v6" = 0 ] || daemon_hooks_ok ip6tables || return 1
	[ "$nat6" = 0 ] || daemon_nat_ok ip6tables true || return 1
	dbus remove tailscale_netfilter_restore
	logger "tailscale: 已恢复 tailscaled 转发链和标记"
}

add_fw_rules(){
	ensure_daemon_filter || return 1
	local lan pre post=
	lan=$(nvram get lan_ipaddr)
	pre=$(nat_prerouting_rules "$tailscale_ipv4" "$lan" "$1") || return 1
	sync_nat_chain PREROUTING "$pre" || return 1
	if [ -n "$lan" ]; then
		post="-A POSTROUTING ! -s $lan/32 -o tailscale0 -m comment --comment tailscale_rule -j MASQUERADE"
	fi
	sync_nat_chain POSTROUTING "$post" || return 1
	repair_proxy_routes "$(dbus get tailscale_exit_node)" || return 1

	# 2. alow incoming
	local DEVICE=tailscale0 fancyss_enabled
	if ip link show dev "$DEVICE" >/dev/null 2>&1; then
		sync_mss_rules add || return 1
		fancyss_enabled=$(dbus get ss_basic_enable)
		echo_date "设置防火墙规则，放行访问网卡：【${DEVICE}】的流量..."
		add_tunnel_forward iptables SHADOWSOCKS "$DEVICE" "$fancyss_enabled" || return 1
		if ip6tables -t filter -S FORWARD >/dev/null 2>&1; then
			add_tunnel_forward ip6tables SHADOWSOCKS6 "$DEVICE" "$fancyss_enabled" || return 1
		fi
	fi

	# NAT reloads share the hot-switch lock. Read the committed settings here.
	apply_network_input ipv4 "$(dbus get tailscale_ipv4_enable)" || return 1
	if ip6tables -t filter -S INPUT >/dev/null 2>&1; then
		apply_network_input ipv6 "$(dbus get tailscale_ipv6_enable)" || return 1
	fi
}

# Only emit allowlisted fields: auth URLs, peer data and full firewall rules
# must never end up in a report a user copies to a support group.
diagnostic_forward() {
    local rules
    rules=$("$1" -t filter -S FORWARD 2>/dev/null) || { echo "不可读取"; return; }
    printf '%s\n' "$rules" | awk -v chain="$2" '
        $1=="-A" && $2=="FORWARD" {
            nr++; iface=proto=port=target="";
            for (i=3;i<NF;i++) {
                if ($i=="-i") iface=$(i+1);
                if ($i=="-p") proto=$(i+1);
                if ($i=="--dport") port=$(i+1);
                if ($i=="-j") target=$(i+1);
            }
            if ((!iface || iface=="tailscale0") && proto=="udp" && port=="443" && target==chain && !quic) quic=nr;
            if (iface=="tailscale0" && !proto && (target=="ts-forward" || target=="ACCEPT") && !tun) tun=nr;
        }
        END {printf "UDP/443→%s：%s；tailscale0 通用转发：%s",chain,quic?"#" quic:"未见",tun?"#" tun:"未见";
            if(quic && tun) printf "（%s）",quic<tun?"QUIC 优先":"通用转发优先"; print ""}'
}

diagnostic_summary() {
    local status core bits state snat exitnode forced key value rules
    status=$(/koolshare/scripts/tailscale_fettle.sh --status-json 2>/dev/null) || status=
    core=$(printf '%s' "$status" | jq -r '.Version // empty' 2>/dev/null)
    [ -n "$core" ] || core=$(/koolshare/bin/tailscale version 2>/dev/null | head -n 1)
    case "$core" in ''|*[!0-9a-zA-Z.+_-]*) core=未知;; esac
    bits=$(dd if=/koolshare/bin/tailscale.combined bs=1 skip=4 count=1 2>/dev/null | hexdump -v -e '1/1 "%u"')
    case "$bits" in 1) bits=32;; 2) bits=64;; *) bits=未知;; esac
    state=$(printf '%s' "$status" | jq -r '.BackendState // empty' 2>/dev/null)
    case "$state" in Running|Starting|Stopped|NeedsLogin|NeedsMachineAuth|NoState|InUseOtherUser) ;; *) state=未知;; esac
    printf 'Tailscale 诊断摘要\n采集时间：%s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')"
    printf '机型 %s / 平台 %s / 内核 %s %s\n' "$(nvram get productid)" "$(cat /koolshare/.valid 2>/dev/null)" "$(uname -r)" "$(uname -m)"
    printf '插件 %s / 核心 %s（%s 位）\n' "$(dbus get tailscale_version)" "$core" "$bits"
    if pidof tailscaled >/dev/null; then
        printf '守护进程：运行；连接状态：%s\n' "$state"
        snat=$(snat_prefs) || snat=
    else
        echo '守护进程：停止；连接状态：离线'
        snat=
    fi
    if [ -n "$status" ]; then
        printf '%s' "$status" | jq -r '"健康提示数：" + ((.Health // [])|length|tostring) + "；节点在线：" + (if .Self.Online == true then "是" elif .Self.Online == false then "否" else "未知" end)'
    fi
    printf 'JFFS 可用：%s KiB；可用内存：%s KiB\n' "$(df -Pk /jffs | awk 'END {print $4}')" "$(awk '/^MemAvailable:/ {print $2; found=1} END {if (!found) print "未知"}' /proc/meminfo)"
    exitnode=$(dbus get tailscale_exit_node)
    case "$snat" in *:1) exitnode=1;; esac
    forced=$(snat_required "$exitnode") || forced=unknown
    case "$forced" in 1) forced='强制开启（已宣告出口且没有系统 IPv4 WAN NAT）';; 0) forced='无需强制';; *) forced='无法判断系统 WAN NAT';; esac
    case "$snat" in 1:*) value=开启;; 0:*) value=关闭;; *) value='不可读取';; esac
    printf 'SNAT 实际值：%s；%s\n' "$value" "$forced"
    for key in src_valid_mark rp_filter; do
        value=$(cat "/proc/sys/net/ipv4/conf/all/$key" 2>/dev/null) || value=未知
        printf '%s=%s ' "$key" "$value"
    done
    printf '\n'
    for key in tailscale_proxy_compat ss_basic_enable; do
        value=$(dbus get "$key")
        case "$key" in tailscale_proxy_compat) key='透明代理兼容'; [ "$value" = 0 ] || value=1;; *) key=fancyss;; esac
        [ "$value" = 1 ] && value=开启 || value=关闭
        printf '%s：%s ' "$key" "$value"
    done
    printf '\nIPv4 FORWARD：'; diagnostic_forward iptables SHADOWSOCKS
    printf 'IPv6 FORWARD：'; diagnostic_forward ip6tables SHADOWSOCKS6
    rules=$(ip -4 rule show 2>/dev/null) || { echo 'IPv4 策略路由：不可读取'; return; }
    printf '%s\n' "$rules" | awk '$1=="18:" && ($0 ~ "fwmark 0x7([ /]|$)") {if (/lookup 52([ ]|$)/) ts=1; if (/lookup main([ ]|$)/) lan=1} END {printf "IPv4 回程规则（优先级 18 / mark 7）：表 52 %s；主路由表 %s\n",ts?"有":"无",lan?"有":"无"}'
    if pidof tailscaled >/dev/null; then
        relay_status 2>/dev/null | jq -r 'if .UDPPort == null then "Peer Relay：关闭" else "Peer Relay：UDP \(.UDPPort)，中继会话 \(.Sessions | length)" end'
    fi
    if [ -f "$LOG_FILE" ]; then
        # Publish only known event names; lines can contain auth URLs or IPs.
        tail -n 60 "$LOG_FILE" | awk '
            /启动完毕/ {last="服务启动完成"; next}
            /关闭tailscaled进程/ {last="停止服务"; next}
            /等待.*授权|请在.*批准/ {last="等待登录或设备审批"; next}
            /失败/ {last="操作失败"; next}
            /强制开启 SNAT/ {last="强制开启 SNAT"; next}
            END {printf "最近插件事件：%s\n", last?last:"未记录可识别事件"}'
    fi
}

# The newest hook owns the delayed check. Never hold a lock while sleeping.
nat_refresh() (
	local rc tailscale_ipv4
	flock -n 8 || return 75
	[ "$(dbus get tailscale_enable)" = 1 ] && pidof tailscaled >/dev/null || return 0
	tailscale_ipv4=$(dbus get tailscale_ipv4)
	wan_guard refresh || logger "tailscale: WAN 直连网段保护未更新，将在下一轮重试"
	configure_src_valid_mark refresh || return 1
	sync_fw_rules refresh || { rc=$?; return "$rc"; }
	snat_result snat_refresh >/dev/null
) 8>"$LOCK_FILE"

nat_recheck() {
	local gen="$1" attempt=0
	sleep 6
	while [ "$(cat /var/run/tailscale-nat.generation 2>/dev/null)" = "$gen" ]; do
		if nat_refresh; then
			logger "tailscale: NAT 延迟复查完成"
			return 0
		fi
		attempt=$((attempt+1))
		[ "$attempt" -lt 8 ] || { logger "tailscale: NAT 延迟复查失败，请检查锁和防火墙状态"; return 1; }
		sleep 2
	done
}

on_nat_reload() {
	local file=/var/run/tailscale-nat.generation
	[ "$(dbus get tailscale_enable)" = 1 ] || return 0
	printf '%s\n' "$$" > "$file.$$" && mv -f "$file.$$" "$file" || return 1
	nat_recheck "$$" </dev/null >/dev/null 2>&1 &
	nat_refresh || logger "tailscale: NAT 即时恢复未完成，已安排延迟复查"
}

case $1 in
--install-check) echo ready; exit 0 ;;
install_start) start_tailscale "$2"; exit $? ;;
--diagnostics) diagnostic_summary; exit $? ;;
route_init) route_init; exit $? ;;
wan_refresh) wan_guard refresh || { logger "tailscale: WAN 直连网段保护更新失败"; exit 1; }; exit 0 ;;
snat_import) import_snat; exit $? ;;
start)
	if [ "${tailscale_enable}" == "1" ]; then
		logger "[软件中心-开机自启]: tailscale自启动开启！"
		start_tailscale | tee -a ${LOG_FILE}
	else
		logger "tailscale插件未开启，跳过！"
	fi
	;;
start_nat)
	on_nat_reload
	exit $?
	;;
stop)
	stop_tailscale | tee -a ${LOG_FILE}
	;;
esac

case $2 in
monitor_view)
    http_response "$(/koolshare/scripts/tailscale_monctl.sh view | base64 | tr -d '\n')"
    ;;
monitor_set)
    set_lock busy
    peer=$3
    [ "$peer" != "-" ] || peer=
    if /koolshare/scripts/tailscale_monctl.sh set "$peer" "$4"; then http_response ok; else http_response error; fi
    unset_lock
    ;;
route_validate)
	compare_lan=$4
	if [ -z "$compare_lan" ]; then
		compare_lan=0
		if [ "$tailscale_advertise_routes" = 1 ] && [ "$tailscale_custom_routes" = 1 ]; then compare_lan=1; fi
	fi
	if canonical=$(validate_custom "$3" "$compare_lan"); then http_response "routes:$canonical"; else http_response "$canonical"; fi
	;;
diagnostics)
	http_response "$(diagnostic_summary | base64 | tr -d '\n')"
	;;
snat_status)
	http_response "$(snat_result "$2" || echo error)"
	;;
ipv4_on|ipv4_off|ipv6_on|ipv6_off|exit_on|exit_off|relay_on|relay_off|compat_on|compat_off|custom_routes_on|custom_routes_off|advertise_routes_on|advertise_routes_off|accept_routes_on|accept_routes_off)
	set_lock busy
	http_response "$(live_setting "$2" "$3" || echo error)"
	unset_lock
	;;
snat_on|snat_off)
	set_lock busy
	http_response "$(snat_result "$2" || echo error)"
	unset_lock
	;;
web_submit)
	set_lock "$1"
	true > ${LOG_FILE}
	http_response "$1"
	# 调试
	# echo_date "$BASH $ARGS" | tee -a ${LOG_FILE}
	if [ "${tailscale_enable}" == "1" ]; then
		start_tailscale >> "${LOG_FILE}" 2>&1
		[ "$?" != 75 ] || exit 0
	else
		echo_date "停止tailscale！" | tee -a ${LOG_FILE}
		stop_tailscale | tee -a ${LOG_FILE}
	fi
	echo XU6J03M6 | tee -a ${LOG_FILE}
	unset_lock
	;;
esac
