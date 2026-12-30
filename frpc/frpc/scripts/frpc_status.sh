#!/bin/sh

export KSROOT=/koolshare
. "$KSROOT/scripts/base.sh"
mkdir -p /tmp/upload

OUT_FILE="/tmp/upload/frpc_status.json"
TMP_FILE="${OUT_FILE}.tmp.$$"
CONF_DIR="/tmp/upload/frpc_conf.d"

jesc() {
	printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g' | tr -d '\r\n'
}

bin_ver=""
[ -x /koolshare/bin/frpc ] && bin_ver="$(/koolshare/bin/frpc -v 2>/dev/null | head -n 1)"
mod_ver="$(dbus get softcenter_module_frpc_version 2>/dev/null)"
[ -n "${mod_ver}" ] || mod_ver="$(dbus get frpc_version 2>/dev/null)"

frpc_pid="$(pidof frpc 2>/dev/null | awk '{print $1}')"
running="false"
mem_kb="0"
uptime_sec="0"
if [ -n "${frpc_pid}" ] && kill -0 "${frpc_pid}" 2>/dev/null; then
	running="true"
	if [ -r "/proc/${frpc_pid}/status" ]; then
		mem_kb="$(awk '/^VmRSS:/ {print $2; exit}' "/proc/${frpc_pid}/status" 2>/dev/null)"
		[ -n "${mem_kb}" ] || mem_kb="0"
	fi
	if [ -r "/proc/${frpc_pid}/stat" ] && [ -r /proc/uptime ]; then
		uptime_sec="$(awk 'NR==FNR{u=$1; next} {sub(/^.*\) /,""); st=$20; d=int(u - st/100); if(d<0) d=0; print d}' /proc/uptime "/proc/${frpc_pid}/stat" 2>/dev/null)"
		[ -n "${uptime_sec}" ] || uptime_sec="0"
	fi
else
	frpc_pid=""
fi

run_mode="$(dbus get frpc_active_run_mode 2>/dev/null)"
[ "${run_mode}" = "multi" ] || run_mode="single"
prof_cnt="$(dbus get frpc_active_profile_count 2>/dev/null)"
case "${prof_cnt}" in
	''|*[!0-9]*) prof_cnt="1" ;;
esac
prof_names="$(dbus get frpc_active_profile_names 2>/dev/null)"

is_custom="$(dbus get frpc_customize_conf 2>/dev/null)"
[ "${is_custom}" = "1" ] && mode="custom" || mode="simple"

conf_file="$(dbus get frpc_active_conf_file 2>/dev/null)"
conf_fmt="$(dbus get frpc_active_conf_format 2>/dev/null)"
conf_files_json="[]"

if [ "${run_mode}" = "multi" ] && [ -d "${CONF_DIR}" ]; then
	conf_name="frpc_conf.d"
	conf_fmt="MULTI"
	_arr="["
	_first=1
	for _cf in "${CONF_DIR}"/*; do
		[ -f "${_cf}" ] || continue
		_bn="${_cf##*/}"
		if [ "${_first}" = "1" ]; then
			_first=0
		else
			_arr="${_arr},"
		fi
		_arr="${_arr}\"frpc_conf.d/$(jesc "${_bn}")\""
	done
	_arr="${_arr}]"
	conf_files_json="${_arr}"
else
	run_mode="single"
	if [ -z "${conf_file}" ] || [ ! -f "${conf_file}" ]; then
		if [ -f /tmp/upload/.frpc.toml ]; then
			conf_file="/tmp/upload/.frpc.toml"
			conf_fmt="TOML"
		elif [ -f /tmp/upload/.frpc.ini ]; then
			conf_file="/tmp/upload/.frpc.ini"
			conf_fmt="INI"
		elif [ -f /tmp/upload/.frpc.yaml ]; then
			conf_file="/tmp/upload/.frpc.yaml"
			conf_fmt="YAML"
		elif [ -f /tmp/upload/.frpc.json ]; then
			conf_file="/tmp/upload/.frpc.json"
			conf_fmt="JSON"
		else
			conf_file=""
			conf_fmt=""
		fi
	fi
	conf_name="${conf_file##*/}"
	if [ -n "${conf_name}" ]; then
		conf_files_json="[\"$(jesc "${conf_name}")\"]"
	fi
fi

has_visitor="false"
if [ -s /tmp/upload/.frpc_stcp.toml ]; then
	has_visitor="true"
	visitor_name=".frpc_stcp.toml"
elif [ -s /tmp/upload/.frpc_stcp.ini ]; then
	has_visitor="true"
	visitor_name=".frpc_stcp.ini"
else
	visitor_name=""
fi

srv_addr="$(dbus get frpc_common_server_addr 2>/dev/null)"
srv_port="$(dbus get frpc_common_server_port 2>/dev/null)"
proto="$(dbus get frpc_common_protocol 2>/dev/null)"
wire="$(dbus get frpc_common_wire_protocol 2>/dev/null)"
log_file="$(dbus get frpc_common_log_file 2>/dev/null)"
log_enabled="false"
if [ -n "${log_file}" ] && [ "${log_file}" != "/dev/null" ]; then
	log_enabled="true"
elif [ -s /tmp/frpc.log ]; then
	log_enabled="true"
fi

printf '{"running":%s,"pid":"%s","mem_kb":%s,"uptime_sec":%s,"bin_version":"%s","plugin_version":"%s","run_mode":"%s","profile_count":%s,"profile_names":"%s","mode":"%s","conf_name":"%s","conf_format":"%s","conf_files":%s,"has_visitor":%s,"visitor_name":"%s","server_addr":"%s","server_port":"%s","protocol":"%s","wire_protocol":"%s","log_enabled":%s}\n' \
	"${running}" \
	"$(jesc "${frpc_pid}")" \
	"${mem_kb}" \
	"${uptime_sec}" \
	"$(jesc "${bin_ver}")" \
	"$(jesc "${mod_ver}")" \
	"$(jesc "${run_mode}")" \
	"${prof_cnt}" \
	"$(jesc "${prof_names}")" \
	"$(jesc "${mode}")" \
	"$(jesc "${conf_name}")" \
	"$(jesc "${conf_fmt}")" \
	"${conf_files_json}" \
	"${has_visitor}" \
	"$(jesc "${visitor_name}")" \
	"$(jesc "${srv_addr}")" \
	"$(jesc "${srv_port}")" \
	"$(jesc "${proto}")" \
	"$(jesc "${wire}")" \
	"${log_enabled}" >"${TMP_FILE}"
mv -f "${TMP_FILE}" "${OUT_FILE}"

if [ -n "${frpc_pid}" ]; then
	if [ "${run_mode}" = "multi" ]; then
		http_response "frpc ${bin_ver} 多配置并行运行正常（${prof_cnt} 份）！PID：${frpc_pid}"
	else
		http_response "frpc ${bin_ver} 进程运行正常！PID：${frpc_pid}"
	fi
else
	http_response "frpc ${bin_ver} 进程未运行！"
fi
