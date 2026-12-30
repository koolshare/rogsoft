#!/bin/sh

export KSROOT=/koolshare
. /koolshare/scripts/base.sh
mkdir -p /tmp/upload

NAME=frpc
BIN=/koolshare/bin/frpc
PROFILES_DIR=/koolshare/configs/frpc_profiles
CONF_DIR=/tmp/upload/frpc_conf.d
TOML_FILE=/tmp/upload/.frpc.toml
INI_FILE=/tmp/upload/.frpc.ini
YAML_FILE=/tmp/upload/.frpc.yaml
JSON_FILE=/tmp/upload/.frpc.json
VISITOR_FILE=/tmp/upload/.frpc_stcp.toml
PID_FILE=/var/run/frpc.pid
SUBMIT_LOG_FILE=/tmp/upload/frpc_submit_log.txt
RUN_LOG_EXPORT=/tmp/upload/frpc_run_log.txt
PROFILES_INDEX_JSON=/tmp/upload/frpc_profiles.json
PROFILE_DETAIL_JSON=/tmp/upload/frpc_profile_detail.json

CONF_FILE="${TOML_FILE}"
CONF_FORMAT="TOML"
RUN_MODE="single"
ENABLED_PROFILES_COUNT=0
ACTIVE_CONF_LIST=""

router_model="$(nvram get odmpid 2>/dev/null)"
[ -z "${router_model}" ] && router_model="$(nvram get productid 2>/dev/null)"
[ -z "${router_model}" ] && router_model="asus-router"

db_get() {
	dbus get "$1" 2>/dev/null | tr -d '\r'
}

submit_log() {
	[ "${FRPC_SUBMIT}" = "1" ] && echo_date "$@"
}

toml_esc() {
	printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr -d '\r\n'
}

jesc() {
	printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr -d '\r\n'
}

is_uint() {
	case "$1" in
		''|*[!0-9]*) return 1 ;;
		*) return 0 ;;
	esac
}

is_safe_id() {
	case "$1" in
		''|*[!A-Za-z0-9_-]*) return 1 ;;
		*) [ "${#1}" -le 40 ] && return 0 || return 1 ;;
	esac
}

detect_custom_format() {
	local f="$1"
	if grep -qE '^[[:space:]]*\[common\][[:space:]]*$' "$f" 2>/dev/null; then
		echo "INI"
		return
	fi
	if grep -qE '^[[:space:]]*server_addr[[:space:]]*=' "$f" 2>/dev/null && ! grep -qE '^[[:space:]]*(serverAddr|\[\[proxies\]\])' "$f" 2>/dev/null; then
		echo "INI"
		return
	fi
	if awk 'NF && $0 !~ /^[[:space:]]*#/ { print substr($1,1,1); exit }' "$f" 2>/dev/null | grep -q '^{$'; then
		echo "JSON"
		return
	fi
	if grep -qE '^[[:space:]]*serverAddr[[:space:]]*:' "$f" 2>/dev/null && ! grep -qE '^[[:space:]]*serverAddr[[:space:]]*=' "$f" 2>/dev/null; then
		echo "YAML"
		return
	fi
	echo "TOML"
}

prof_meta_get() {
	local f="$1" key="$2"
	awk -v k="#${key}=" 'index($0, k)==1 { print substr($0, length(k)+1); exit }' "$f" 2>/dev/null | tr -d '\r'
}

prof_kv_get() {
	local f="$1" key="$2"
	awk -v k="${key}=" 'index($0, k)==1 { print substr($0, length(k)+1); exit }' "$f" 2>/dev/null | tr -d '\r'
}

has_any_profiles() {
	local f
	for f in "${PROFILES_DIR}"/*.prof; do
		[ -f "$f" ] && return 0
	done
	return 1
}

bootstrap_default_profile() {
	mkdir -p "${PROFILES_DIR}"
	if has_any_profiles; then
		return 0
	fi
	local pf="${PROFILES_DIR}/default.prof"
	local now_str name_b64
	now_str="$(TZ=UTC-8 date '+%Y-%m-%d %H:%M' 2>/dev/null || date '+%Y-%m-%d %H:%M')"
	name_b64="$(printf '%s' '默认配置' | base64_encode | tr -d '\r\n')"
	{
		echo "#META_ID=default"
		echo "#META_NAME=${name_b64}"
		echo "#META_ENABLED=1"
		echo "#META_UPDATED=${now_str}"
		dbus list frpc_ 2>/dev/null | awk -F= '
			$1 ~ /^frpc_(common_|customize_conf$|config$|proto_node_|subname_node_|subdomain_node_|localhost_node_|localport_node_|remoteport_node_|encryption_node_|gzip_node_|enable_node_)/ {
				print $0
			}
		'
	} >"${pf}.tmp.$$"
	chmod 0600 "${pf}.tmp.$$" 2>/dev/null || true
	mv -f "${pf}.tmp.$$" "${pf}"
}

sync_default_profile_to_dbus() {
	local pf="${PROFILES_DIR}/default.prof"
	[ -f "$pf" ] || return 0
	local k v line
	# Clear old node keys first so deleted rules in default do not linger
	for k in $(dbus list frpc_ 2>/dev/null | awk -F= '$1 ~ /^frpc_(proto|subname|subdomain|localhost|localport|remoteport|encryption|gzip|enable)_node_/ {print $1}'); do
		dbus remove "$k" >/dev/null 2>&1 || true
	done
	while IFS= read -r line; do
		case "$line" in
			''|'#'*) continue ;;
		esac
		k="${line%%=*}"
		v="${line#*=}"
		case "$k" in
			frpc_common_cron_time|frpc_common_cron_hour_min) continue ;;
			frpc_common_*|frpc_customize_conf|frpc_config|frpc_*_node_*)
				dbus set "${k}=${v}" >/dev/null 2>&1 || true
				;;
		esac
	done < "$pf"
}

export_profiles_index() {
	bootstrap_default_profile
	local tmp="${PROFILES_INDEX_JSON}.tmp.$$"
	local f pid name_b64 en upd is_cust fmt rules srv port proto wire first=1 seen_default=0
	local raw_tmp="/tmp/upload/.frpc_idx_chk.$$"
	{
		printf '['
		# Put default first if present, then remaining sorted
		for f in "${PROFILES_DIR}/default.prof" "${PROFILES_DIR}"/*.prof; do
			[ -f "$f" ] || continue
			pid="${f##*/}"
			pid="${pid%.prof}"
			if [ "$pid" = "default" ]; then
				[ "${seen_default}" = "1" ] && continue
				seen_default=1
			fi
			name_b64="$(prof_meta_get "$f" "META_NAME")"
			[ -n "${name_b64}" ] || name_b64="$(printf '%s' "${pid}" | base64_encode | tr -d '\r\n')"
			en="$(prof_meta_get "$f" "META_ENABLED")"
			[ "${en}" = "0" ] && en="false" || en="true"
			upd="$(prof_meta_get "$f" "META_UPDATED")"
			is_cust="$(prof_kv_get "$f" "frpc_customize_conf")"
			if [ "${is_cust}" = "1" ]; then
				mode="custom"
				rules="0"
				prof_kv_get "$f" "frpc_config" | base64_decode >"${raw_tmp}" 2>/dev/null || true
				if [ -s "${raw_tmp}" ]; then
					fmt="$(detect_custom_format "${raw_tmp}")"
				else
					fmt="TOML"
				fi
				rm -f "${raw_tmp}"
				srv=""
				port=""
				proto=""
				wire=""
			else
				mode="simple"
				fmt="TOML"
				rules="$(awk -F= '$1 ~ /^frpc_localhost_node_[0-9]+$/ && $2 != "" {c++} END{print c+0}' "$f" 2>/dev/null)"
				srv="$(prof_kv_get "$f" "frpc_common_server_addr")"
				port="$(prof_kv_get "$f" "frpc_common_server_port")"
				proto="$(prof_kv_get "$f" "frpc_common_protocol")"
				[ -n "${proto}" ] || proto="tcp"
				wire="$(prof_kv_get "$f" "frpc_common_wire_protocol")"
			fi
			if [ "${first}" = "1" ]; then
				first=0
			else
				printf ','
			fi
			printf '{"id":"%s","name_b64":"%s","enabled":%s,"updated":"%s","mode":"%s","format":"%s","rules":%s,"server_addr":"%s","server_port":"%s","protocol":"%s","wire_protocol":"%s"}' \
				"$(jesc "${pid}")" \
				"$(jesc "${name_b64}")" \
				"${en}" \
				"$(jesc "${upd}")" \
				"$(jesc "${mode}")" \
				"$(jesc "${fmt}")" \
				"${rules:-0}" \
				"$(jesc "${srv}")" \
				"$(jesc "${port}")" \
				"$(jesc "${proto}")" \
				"$(jesc "${wire}")"
		done
		printf ']\n'
	} >"${tmp}"
	mv -f "${tmp}" "${PROFILES_INDEX_JSON}"
}

export_profile_detail() {
	local pid="$1"
	bootstrap_default_profile
	is_safe_id "${pid}" || return 1
	local pf="${PROFILES_DIR}/${pid}.prof"
	[ -f "$pf" ] || return 1
	local tmp="${PROFILE_DETAIL_JSON}.tmp.$$"
	local name_b64 en upd
	name_b64="$(prof_meta_get "$pf" "META_NAME")"
	en="$(prof_meta_get "$pf" "META_ENABLED")"
	[ "${en}" = "0" ] && en="false" || en="true"
	upd="$(prof_meta_get "$pf" "META_UPDATED")"

	{
		printf '{"id":"%s","name_b64":"%s","enabled":%s,"updated":"%s","fields":{' \
			"$(jesc "${pid}")" "$(jesc "${name_b64}")" "${en}" "$(jesc "${upd}")"
		awk '
			BEGIN { first = 1 }
			/^#/ || /^[[:space:]]*$/ { next }
			{
				idx = index($0, "=")
				if (idx <= 1) next
				k = substr($0, 1, idx - 1)
				v = substr($0, idx + 1)
				gsub(/\r/, "", v)
				gsub(/\\/, "\\\\", k); gsub(/"/, "\\\"", k)
				gsub(/\\/, "\\\\", v); gsub(/"/, "\\\"", v)
				if (!first) printf ","
				first = 0
				printf "\"%s\":\"%s\"", k, v
			}
		' "$pf"
		printf '}}\n'
	} >"${tmp}"
	mv -f "${tmp}" "${PROFILE_DETAIL_JSON}"
	return 0
}

save_profile_from_blob() {
	local pid="$1"
	bootstrap_default_profile
	is_safe_id "${pid}" || { submit_log "错误：配置 ID 不合法"; return 1; }
	local pf="${PROFILES_DIR}/${pid}.prof"
	local tmp="${pf}.tmp.$$"
	local now_str
	now_str="$(TZ=UTC-8 date '+%Y-%m-%d %H:%M' 2>/dev/null || date '+%Y-%m-%d %H:%M')"

	dbus get frpc_profile_blob 2>/dev/null | base64_decode >"${tmp}.raw" 2>/dev/null || true
	dbus remove frpc_profile_blob >/dev/null 2>&1 || true
	if [ ! -s "${tmp}.raw" ]; then
		rm -f "${tmp}.raw"
		submit_log "错误：未收到配置保存数据"
		return 1
	fi

	# Sanitize and normalize profile file
	{
		echo "#META_ID=${pid}"
		awk -v now="${now_str}" '
			/^#META_NAME=/ { print $0; next }
			/^#META_ENABLED=/ { print $0; next }
			/^#META_/ { next }
			/^frpc_(common_|customize_conf=|config=|proto_node_|subname_node_|subdomain_node_|localhost_node_|localport_node_|remoteport_node_|encryption_node_|gzip_node_|enable_node_)/ {
				gsub(/\r/, "", $0)
				print $0
			}
			END { print "#META_UPDATED=" now }
		' "${tmp}.raw"
	} >"${tmp}"
	rm -f "${tmp}.raw"
	chmod 0600 "${tmp}" 2>/dev/null || true
	mv -f "${tmp}" "${pf}"
	[ "${pid}" = "default" ] && sync_default_profile_to_dbus
	export_profiles_index
	return 0
}

toggle_profile_enabled() {
	local pid="$1" val="$2"
	bootstrap_default_profile
	is_safe_id "${pid}" || return 1
	local pf="${PROFILES_DIR}/${pid}.prof"
	[ -f "$pf" ] || return 1
	[ "${val}" = "0" ] || val="1"
	local tmp="${pf}.tmp.$$"
	awk -v v="${val}" '
		BEGIN { found = 0 }
		/^#META_ENABLED=/ { print "#META_ENABLED=" v; found = 1; next }
		{ print $0 }
		END { if (!found) print "#META_ENABLED=" v }
	' "$pf" >"${tmp}"
	chmod 0600 "${tmp}" 2>/dev/null || true
	mv -f "${tmp}" "${pf}"
	export_profiles_index
	return 0
}

delete_profile_by_id() {
	local pid="$1"
	bootstrap_default_profile
	is_safe_id "${pid}" || return 1
	local pf="${PROFILES_DIR}/${pid}.prof"
	[ -f "$pf" ] || return 1
	local cnt=0 f
	for f in "${PROFILES_DIR}"/*.prof; do
		[ -f "$f" ] && cnt=$((cnt + 1))
	done
	if [ "${cnt}" -le 1 ]; then
		return 2
	fi
	rm -f "$pf"
	export_profiles_index
	return 0
}

fun_ntp_sync() {
	local ntp_server start_time
	ntp_server="$(nvram get ntp_server0 2>/dev/null)"
	start_time="$(date +%Y%m%d 2>/dev/null)"
	[ -n "${ntp_server}" ] && ntpclient -h "${ntp_server}" -i3 -l -s >/dev/null 2>&1 || true
	if [ "${start_time}" = "$(date +%Y%m%d 2>/dev/null)" ]; then
		ntpclient -h ntp1.aliyun.com -i3 -l -s >/dev/null 2>&1 || true
	fi
}

# Render one .prof file to <out_base>.<ext>; sets RENDER_OUT_FILE & RENDER_OUT_FMT
render_profile_file() {
	local pf="$1" out_base="$2" is_multi="$3"
	local is_custom tmp_custom fmt
	local server_addr server_port protocol tcp_mux wire_protocol tls_enable pool_count
	local token common_user client_id log_file log_level log_max_days
	local server_nu nu subname proto local_ip local_port remote_port domains enc comp enabled
	local has_visitor=0 first_dom d dom_list

	RENDER_OUT_FILE=""
	RENDER_OUT_FMT=""

	is_custom="$(prof_kv_get "$pf" "frpc_customize_conf")"
	if [ "${is_custom}" = "1" ]; then
		tmp_custom="/tmp/upload/.frpc_custom.tmp.$$"
		prof_kv_get "$pf" "frpc_config" | base64_decode >"${tmp_custom}" 2>/dev/null || true
		if [ ! -s "${tmp_custom}" ]; then
			rm -f "${tmp_custom}"
			submit_log "错误：自定义配置内容为空！"
			return 1
		fi
		fmt="$(detect_custom_format "${tmp_custom}")"
		RENDER_OUT_FMT="${fmt}"
		case "${fmt}" in
			INI)  RENDER_OUT_FILE="${out_base}.ini" ;;
			YAML) RENDER_OUT_FILE="${out_base}.yaml" ;;
			JSON) RENDER_OUT_FILE="${out_base}.json" ;;
			*)    RENDER_OUT_FILE="${out_base}.toml" ;;
		esac
		mv -f "${tmp_custom}" "${RENDER_OUT_FILE}"
		chmod 0600 "${RENDER_OUT_FILE}" 2>/dev/null || true
		return 0
	fi

	RENDER_OUT_FILE="${out_base}.toml"
	RENDER_OUT_FMT="TOML"
	server_addr="$(prof_kv_get "$pf" "frpc_common_server_addr")"
	server_port="$(prof_kv_get "$pf" "frpc_common_server_port")"
	protocol="$(prof_kv_get "$pf" "frpc_common_protocol")"
	tcp_mux="$(prof_kv_get "$pf" "frpc_common_tcp_mux")"
	wire_protocol="$(prof_kv_get "$pf" "frpc_common_wire_protocol")"
	tls_enable="$(prof_kv_get "$pf" "frpc_common_tls_enable")"
	pool_count="$(prof_kv_get "$pf" "frpc_common_pool_count")"
	token="$(prof_kv_get "$pf" "frpc_common_privilege_token")"
	common_user="$(prof_kv_get "$pf" "frpc_common_user")"
	client_id="$(prof_kv_get "$pf" "frpc_common_client_id")"
	log_file="$(prof_kv_get "$pf" "frpc_common_log_file")"
	log_level="$(prof_kv_get "$pf" "frpc_common_log_level")"
	log_max_days="$(prof_kv_get "$pf" "frpc_common_log_max_days")"

	if [ -z "${server_addr}" ] || ! is_uint "${server_port}"; then
		submit_log "错误：服务器地址或端口无效！"
		return 1
	fi
	[ -n "${protocol}" ] || protocol="tcp"
	[ -n "${tcp_mux}" ] || tcp_mux="true"
	[ -n "${common_user}" ] || common_user="${router_model}"
	[ -n "${log_file}" ] || log_file="/dev/null"
	[ -n "${log_level}" ] || log_level="info"
	is_uint "${log_max_days}" || log_max_days="3"

	{
		echo "# frpc TOML configuration (generated by KoolCenter frpc)"
		printf 'serverAddr = "%s"\n' "$(toml_esc "${server_addr}")"
		printf 'serverPort = %s\n' "${server_port}"
		printf 'user = "%s"\n' "$(toml_esc "${common_user}")"
		if [ "${is_multi}" = "1" ]; then
			echo "loginFailExit = false"
		fi
		if [ -n "${client_id}" ]; then
			printf 'clientID = "%s"\n' "$(toml_esc "${client_id}")"
		fi
		if [ -n "${token}" ]; then
			echo ""
			echo 'auth.method = "token"'
			printf 'auth.token = "%s"\n' "$(toml_esc "${token}")"
		fi
		echo ""
		printf 'transport.protocol = "%s"\n' "$(toml_esc "${protocol}")"
		if [ "${tcp_mux}" = "false" ]; then
			echo "transport.tcpMux = false"
		else
			echo "transport.tcpMux = true"
		fi
		case "${wire_protocol}" in
			v1|v2) printf 'transport.wireProtocol = "%s"\n' "${wire_protocol}" ;;
		esac
		case "${tls_enable}" in
			true|false) printf 'transport.tls.enable = %s\n' "${tls_enable}" ;;
		esac
		if is_uint "${pool_count}" && [ "${pool_count}" -gt 0 ]; then
			printf 'transport.poolCount = %s\n' "${pool_count}"
		fi
		if [ "${log_file}" != "/dev/null" ]; then
			echo ""
			printf 'log.to = "%s"\n' "$(toml_esc "${log_file}")"
			printf 'log.level = "%s"\n' "$(toml_esc "${log_level}")"
			printf 'log.maxDays = %s\n' "${log_max_days}"
		fi
	} >"${RENDER_OUT_FILE}"

	server_nu="$(awk -F= '$1 ~ /^frpc_localhost_node_[0-9]+$/ && $2 != "" { sub(/^frpc_localhost_node_/, "", $1); print $1 }' "$pf" 2>/dev/null | sort -n)"
	for nu in ${server_nu}; do
		subname="$(prof_kv_get "$pf" "frpc_subname_node_${nu}")"
		proto="$(prof_kv_get "$pf" "frpc_proto_node_${nu}")"
		local_ip="$(prof_kv_get "$pf" "frpc_localhost_node_${nu}")"
		local_port="$(prof_kv_get "$pf" "frpc_localport_node_${nu}")"
		remote_port="$(prof_kv_get "$pf" "frpc_remoteport_node_${nu}")"
		domains="$(prof_kv_get "$pf" "frpc_subdomain_node_${nu}")"
		enc="$(prof_kv_get "$pf" "frpc_encryption_node_${nu}")"
		comp="$(prof_kv_get "$pf" "frpc_gzip_node_${nu}")"
		enabled="$(prof_kv_get "$pf" "frpc_enable_node_${nu}")"

		[ -n "${subname}" ] && [ -n "${proto}" ] && [ -n "${local_ip}" ] && is_uint "${local_port}" || continue
		[ "${enabled}" = "false" ] || enabled="true"
		[ "${enc}" = "true" ] || enc="false"
		[ "${comp}" = "true" ] || comp="false"

		{
			echo ""
			echo "[[proxies]]"
			printf 'name = "%s"\n' "$(toml_esc "${subname}")"
			printf 'type = "%s"\n' "$(toml_esc "${proto}")"
			printf 'enabled = %s\n' "${enabled}"
			printf 'localIP = "%s"\n' "$(toml_esc "${local_ip}")"
			printf 'localPort = %s\n' "${local_port}"

			case "${proto}" in
				tcp|udp)
					if is_uint "${remote_port}"; then
						printf 'remotePort = %s\n' "${remote_port}"
					fi
					printf 'transport.useEncryption = %s\n' "${enc}"
					printf 'transport.useCompression = %s\n' "${comp}"
					;;
				stcp|xtcp|sudp)
					if [ -n "${domains}" ] && [ "${domains}" != "none" ]; then
						printf 'secretKey = "%s"\n' "$(toml_esc "${domains}")"
					fi
					[ "${enc}" = "true" ] && echo "transport.useEncryption = true"
					[ "${comp}" = "true" ] && echo "transport.useCompression = true"
					has_visitor=1
					;;
				http|https)
					if [ -n "${domains}" ] && [ "${domains}" != "none" ]; then
						dom_list=""
						first_dom=1
						OLDIFS="${IFS}"
						IFS=','
						for d in ${domains}; do
							d="$(printf '%s' "$d" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
							[ -n "$d" ] || continue
							if [ "${first_dom}" = "1" ]; then
								dom_list="\"$(toml_esc "$d")\""
								first_dom=0
							else
								dom_list="${dom_list}, \"$(toml_esc "$d")\""
							fi
						done
						IFS="${OLDIFS}"
						[ -n "${dom_list}" ] && printf 'customDomains = [%s]\n' "${dom_list}"
					fi
					printf 'transport.useEncryption = %s\n' "${enc}"
					printf 'transport.useCompression = %s\n' "${comp}"
					;;
			esac
		} >>"${RENDER_OUT_FILE}"
	done

	if [ "${has_visitor}" = "1" ]; then
		{
			echo "# frpc visitor (STCP / XTCP / SUDP) reference configuration (TOML)"
			printf 'serverAddr = "%s"\n' "$(toml_esc "${server_addr}")"
			printf 'serverPort = %s\n' "${server_port}"
			if [ -n "${token}" ]; then
				echo 'auth.method = "token"'
				printf 'auth.token = "%s"\n' "$(toml_esc "${token}")"
			fi
		} >"${VISITOR_FILE}"
		for nu in ${server_nu}; do
			proto="$(prof_kv_get "$pf" "frpc_proto_node_${nu}")"
			case "${proto}" in
				stcp|xtcp|sudp) ;;
				*) continue ;;
			esac
			subname="$(prof_kv_get "$pf" "frpc_subname_node_${nu}")"
			domains="$(prof_kv_get "$pf" "frpc_subdomain_node_${nu}")"
			[ -n "${subname}" ] || continue
			{
				echo ""
				echo "[[visitors]]"
				printf 'name = "%s_visitor"\n' "$(toml_esc "${subname}")"
				printf 'type = "%s"\n' "${proto}"
				printf 'serverName = "%s.%s"\n' "$(toml_esc "${common_user}")" "$(toml_esc "${subname}")"
				printf 'secretKey = "%s"\n' "$(toml_esc "${domains}")"
				echo 'bindAddr = "127.0.0.1"'
				echo 'bindPort = 9000'
			} >>"${VISITOR_FILE}"
		done
		chmod 0600 "${VISITOR_FILE}" 2>/dev/null || true
	fi

	chmod 0600 "${RENDER_OUT_FILE}" 2>/dev/null || true
	return 0
}

generate_config() {
	bootstrap_default_profile
	rm -f "${TOML_FILE}" "${INI_FILE}" "${YAML_FILE}" "${JSON_FILE}" "${VISITOR_FILE}"
	rm -rf "${CONF_DIR}"

	local enabled_files="" f pid en cnt=0 pname seen_default=0
	for f in "${PROFILES_DIR}/default.prof" "${PROFILES_DIR}"/*.prof; do
		[ -f "$f" ] || continue
		pid="${f##*/}"; pid="${pid%.prof}"
		if [ "$pid" = "default" ]; then
			[ "${seen_default}" = "1" ] && continue
			seen_default=1
		fi
		en="$(prof_meta_get "$f" "META_ENABLED")"
		[ "${en}" = "0" ] && continue
		enabled_files="${enabled_files} ${f}"
		cnt=$((cnt + 1))
	done

	ENABLED_PROFILES_COUNT="${cnt}"
	if [ "${cnt}" -eq 0 ]; then
		submit_log "错误：当前没有任何配置处于「参与运行」状态，请至少开启一份配置！"
		return 1
	fi

	if [ "${cnt}" -eq 1 ]; then
		RUN_MODE="single"
		for f in ${enabled_files}; do
			pid="${f##*/}"; pid="${pid%.prof}"
			pname="$(prof_meta_get "$f" "META_NAME" | base64_decode 2>/dev/null)"
			[ -n "${pname}" ] || pname="${pid}"
			render_profile_file "$f" "/tmp/upload/.frpc" "0" || return 1
			CONF_FILE="${RENDER_OUT_FILE}"
			CONF_FORMAT="${RENDER_OUT_FMT}"
			ACTIVE_CONF_LIST="${CONF_FILE}"
			dbus set frpc_active_run_mode="single" >/dev/null 2>&1 || true
			dbus set frpc_active_conf_file="${CONF_FILE}" >/dev/null 2>&1 || true
			dbus set frpc_active_conf_format="${CONF_FORMAT}" >/dev/null 2>&1 || true
			dbus set frpc_active_profile_count="1" >/dev/null 2>&1 || true
			dbus set frpc_active_profile_names="${pname}" >/dev/null 2>&1 || true
			submit_log "已生成配置【${pname}】（${CONF_FORMAT}）：${CONF_FILE}"
		done
		return 0
	fi

	# Multi-config single-process mode via --config-dir
	RUN_MODE="multi"
	mkdir -p "${CONF_DIR}"
	chmod 0700 "${CONF_DIR}" 2>/dev/null || true
	ACTIVE_CONF_LIST=""
	local names_joined="" idx=0
	for f in ${enabled_files}; do
		idx=$((idx + 1))
		pid="${f##*/}"; pid="${pid%.prof}"
		pname="$(prof_meta_get "$f" "META_NAME" | base64_decode 2>/dev/null)"
		[ -n "${pname}" ] || pname="${pid}"
		render_profile_file "$f" "${CONF_DIR}/${idx}_${pid}" "1" || {
			submit_log "配置【${pname}】生成失败！"
			return 1
		}
		ACTIVE_CONF_LIST="${ACTIVE_CONF_LIST} ${RENDER_OUT_FILE}"
		if [ -z "${names_joined}" ]; then
			names_joined="${pname}"
		else
			names_joined="${names_joined} + ${pname}"
		fi
		submit_log "已生成并行配置 #${idx}【${pname}】（${RENDER_OUT_FMT}）：${RENDER_OUT_FILE}"
	done

	CONF_FILE="${CONF_DIR}"
	CONF_FORMAT="MULTI(${cnt})"
	dbus set frpc_active_run_mode="multi" >/dev/null 2>&1 || true
	dbus set frpc_active_conf_file="${CONF_DIR}" >/dev/null 2>&1 || true
	dbus set frpc_active_conf_format="MULTI" >/dev/null 2>&1 || true
	dbus set frpc_active_profile_count="${cnt}" >/dev/null 2>&1 || true
	dbus set frpc_active_profile_names="${names_joined}" >/dev/null 2>&1 || true
	return 0
}

verify_config() {
	local out rc f ok_all=1
	if [ ! -x "${BIN}" ]; then
		submit_log "错误：未找到可执行文件 ${BIN}"
		return 1
	fi
	for f in ${ACTIVE_CONF_LIST}; do
		if [ ! -s "$f" ]; then
			submit_log "错误：配置文件 $f 不存在或为空"
			ok_all=0
			continue
		fi
		out="$("${BIN}" verify -c "$f" 2>&1)"
		rc=$?
		if [ "${rc}" -eq 0 ]; then
			submit_log "配置校验通过：${out}"
		else
			submit_log "配置校验失败（${f##*/}）："
			submit_log "${out}"
			ok_all=0
		fi
	done
	[ "${ok_all}" = "1" ] && return 0 || return 1
}

fun_start_stop() {
	local en binver
	en="$(db_get frpc_enable)"
	binver="$("${BIN}" -v 2>/dev/null | head -n 1)"
	[ -n "${binver}" ] && dbus set frpc_client_version="${binver}" >/dev/null 2>&1 || true

	if [ "${en}" = "1" ]; then
		generate_config || return 1
		verify_config || return 1
		killall frpc >/dev/null 2>&1 || true
		sleep 1
		export GOGC=40
		if [ "${RUN_MODE}" = "multi" ]; then
			start-stop-daemon -S -q -b -m -p "${PID_FILE}" -x "${BIN}" -- --config-dir "${CONF_DIR}" </dev/null >/dev/null 2>&1
		else
			start-stop-daemon -S -q -b -m -p "${PID_FILE}" -x "${BIN}" -- -c "${CONF_FILE}" </dev/null >/dev/null 2>&1
		fi
		return 0
	else
		submit_log "正在停止 frpc 服务..."
		killall frpc >/dev/null 2>&1 || true
		rm -f "${PID_FILE}"
		return 0
	fi
}

fun_nat_start() {
	if [ "$(db_get frpc_enable)" = "1" ]; then
		[ ! -L "/koolshare/init.d/N99frpc.sh" ] && ln -sf /koolshare/scripts/frpc_config.sh /koolshare/init.d/N99frpc.sh
	else
		rm -f /koolshare/init.d/N99frpc.sh >/dev/null 2>&1 || true
	fi
}

fun_crontab() {
	local en ctime cunit
	en="$(db_get frpc_enable)"
	ctime="$(db_get frpc_common_cron_time)"
	cunit="$(db_get frpc_common_cron_hour_min)"
	if [ "${en}" = "1" ]; then
		if ! is_uint "${ctime}" || [ "${ctime}" = "0" ]; then
			cru d frpc_monitor >/dev/null 2>&1 || true
		elif [ "${cunit}" = "hour" ]; then
			cru a frpc_monitor "0 */${ctime} * * * /bin/sh /koolshare/scripts/frpc_config.sh start"
		else
			cru a frpc_monitor "*/${ctime} * * * * /bin/sh /koolshare/scripts/frpc_config.sh start"
		fi
	else
		cru d frpc_monitor >/dev/null 2>&1 || true
	fi
}

export_run_log() {
	local lf
	lf="$(db_get frpc_common_log_file)"
	[ -n "${lf}" ] || lf="/tmp/frpc.log"
	if [ -r /tmp/frpc.log ] && [ -s /tmp/frpc.log ]; then
		tail -n 250 /tmp/frpc.log >"${RUN_LOG_EXPORT}.tmp.$$" 2>/dev/null || true
	elif [ "${lf}" != "/dev/null" ] && [ -r "${lf}" ]; then
		tail -n 250 "${lf}" >"${RUN_LOG_EXPORT}.tmp.$$" 2>/dev/null || true
		[ -s "${RUN_LOG_EXPORT}.tmp.$$" ] || printf '日志文件 %s 当前为空。\n' "${lf}" >"${RUN_LOG_EXPORT}.tmp.$$"
	else
		printf '当前暂无运行日志（可在简单设置「高级传输与日志」开启日志记录，或在自定义配置中设置 log.to = "/tmp/frpc.log"）。\n' >"${RUN_LOG_EXPORT}.tmp.$$"
	fi
	mv -f "${RUN_LOG_EXPORT}.tmp.$$" "${RUN_LOG_EXPORT}"
}

clear_run_log() {
	local lf
	lf="$(db_get frpc_common_log_file)"
	if [ -n "${lf}" ] && [ "${lf}" != "/dev/null" ] && [ -w "${lf}" ]; then
		: >"${lf}"
	fi
	[ -w /tmp/frpc.log ] && : >/tmp/frpc.log
	: >"${RUN_LOG_EXPORT}"
}

run_apply_async() {
	local save_pid="$1"
	(
		FRPC_SUBMIT=1
		export FRPC_SUBMIT
		echo_date "开始应用 frpc 配置..."
		if [ -n "${save_pid}" ]; then
			if ! save_profile_from_blob "${save_pid}"; then
				echo_date "保存配置失败，未重启服务。"
				echo "FRPC_RESULT=FAIL"
				echo "XU6J03M16"
				exit 1
			fi
		fi
		fun_ntp_sync
		if [ "$(db_get frpc_enable)" = "1" ]; then
			echo_date "准备启动 frpc 服务..."
		else
			echo_date "准备停止 frpc 服务..."
		fi
		if fun_start_stop; then
			fun_nat_start
			fun_crontab
			if [ "$(db_get frpc_enable)" = "1" ]; then
				_ok=0
				_i=0
				_pid=""
				while [ "${_i}" -lt 3 ]; do
					sleep 1
					_pid=""
					[ -f "${PID_FILE}" ] && _pid="$(tr -cd '0-9' < "${PID_FILE}" 2>/dev/null)"
					if [ -n "${_pid}" ] && kill -0 "${_pid}" 2>/dev/null; then
						_ok=1
						break
					fi
					_i=$((_i + 1))
				done
				if [ "${_ok}" = "1" ]; then
					if [ "${RUN_MODE}" = "multi" ]; then
						echo_date "frpc 启动成功（单进程多配置并行：${ENABLED_PROFILES_COUNT} 份），PID：${_pid}"
					else
						echo_date "frpc 启动成功，PID：${_pid}（配置：${CONF_FILE}，格式：${CONF_FORMAT}）"
					fi
					echo "FRPC_RESULT=OK"
				else
					echo_date "frpc 启动后未能保持运行，请检查服务器连通性、Token 或运行日志！"
					if [ -r /tmp/frpc.log ]; then
						echo_date "--- /tmp/frpc.log 末尾 ---"
						tail -n 15 /tmp/frpc.log 2>/dev/null || true
					fi
					echo "FRPC_RESULT=FAIL"
				fi
			else
				sleep 1
				if pidof frpc >/dev/null 2>&1; then
					echo_date "frpc 停止失败，请稍后重试！"
					echo "FRPC_RESULT=FAIL"
				else
					echo_date "frpc 已停止。"
					echo "FRPC_RESULT=OK"
				fi
			fi
		else
			echo_date "配置生成或校验失败，未重启服务。"
			echo "FRPC_RESULT=FAIL"
		fi
		echo "XU6J03M16"
	) >"${SUBMIT_LOG_FILE}" 2>&1 &
}

# Handle N99* nat-start safely
case "${0##*/}" in
	N99*)
		if [ "$(db_get frpc_enable)" = "1" ]; then
			fun_ntp_sync
			fun_start_stop
			fun_crontab
		fi
		exit 0
		;;
esac

case "$ACTION" in
	start)
		fun_ntp_sync
		fun_start_stop
		fun_nat_start
		fun_crontab
		;;
	stop)
		killall frpc >/dev/null 2>&1 || true
		rm -f "${PID_FILE}"
		cru d frpc_monitor >/dev/null 2>&1 || true
		;;
	start_nat)
		if [ "$(db_get frpc_enable)" = "1" ]; then
			fun_ntp_sync
			fun_start_stop
			fun_crontab
		fi
		;;
esac

case "$2" in
	1)
		# Apply (optionally saving profile $3 from frpc_profile_blob first)
		run_apply_async "$3"
		http_response "$1"
		;;
	2)
		export_run_log
		http_response "ok"
		;;
	3)
		clear_run_log
		http_response "ok"
		;;
	4)
		# Verify-only (optionally saving profile $3 first without restarting service)
		(
			FRPC_SUBMIT=1
			export FRPC_SUBMIT
			echo_date "开始仅校验 frpc 配置（不重启服务）..."
			_verify_ok=1
			if [ -n "$3" ]; then
				if ! save_profile_from_blob "$3"; then
					echo_date "保存配置失败。"
					echo "FRPC_RESULT=FAIL"
					echo "XU6J03M16"
					exit 1
				fi
				# If the currently edited profile is not enabled, still verify it individually
				if [ "$(prof_meta_get "${PROFILES_DIR}/$3.prof" "META_ENABLED")" = "0" ]; then
					echo_date "当前配置处于未启用状态，先单独校验该配置..."
					if render_profile_file "${PROFILES_DIR}/$3.prof" "/tmp/upload/.frpc_verify_cur" "0"; then
						_vout="$("${BIN}" verify -c "${RENDER_OUT_FILE}" 2>&1)"
						_vrc=$?
						rm -f "${RENDER_OUT_FILE}"
						if [ "${_vrc}" -eq 0 ]; then
							echo_date "当前配置校验通过：${_vout}"
						else
							echo_date "当前配置校验失败：${_vout}"
							_verify_ok=0
						fi
					else
						_verify_ok=0
					fi
				fi
			fi
			if [ "${_verify_ok}" = "1" ] && generate_config && verify_config; then
				echo_date "配置校验完成，语法与字段均正常。"
				echo "FRPC_RESULT=OK"
			else
				echo_date "配置校验未通过，请根据上方提示修正。"
				echo "FRPC_RESULT=FAIL"
			fi
			echo "XU6J03M16"
		) >"${SUBMIT_LOG_FILE}" 2>&1 &
		http_response "$1"
		;;
	5)
		# List all saved profiles -> /tmp/upload/frpc_profiles.json
		export_profiles_index
		http_response "ok"
		;;
	6)
		# Save profile $3 from frpc_profile_blob WITHOUT restarting
		if save_profile_from_blob "$3"; then
			http_response "ok"
		else
			http_response "fail"
		fi
		;;
	7)
		# Load profile $3 detail -> /tmp/upload/frpc_profile_detail.json
		if export_profile_detail "$3"; then
			http_response "ok"
		else
			http_response "fail"
		fi
		;;
	8)
		# Toggle profile $3 enabled=$4 WITHOUT restarting
		if toggle_profile_enabled "$3" "$4"; then
			http_response "ok"
		else
			http_response "fail"
		fi
		;;
	9)
		# Delete profile $3
		delete_profile_by_id "$3"
		rc=$?
		if [ "${rc}" -eq 0 ]; then
			http_response "ok"
		elif [ "${rc}" -eq 2 ]; then
			http_response "last_one"
		else
			http_response "fail"
		fi
		;;
esac
