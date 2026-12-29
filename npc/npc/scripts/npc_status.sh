#!/bin/sh

. /koolshare/scripts/base.sh

BIN="/koolshare/bin/npc"
pid="$(pidof npc 2>/dev/null)"

# 新版 npc -version 输出：Version: x / Core version: y / 一句提示
_ver_out="$(${BIN} -version 2>/dev/null | tr -d '\r')"
ver="$(echo "${_ver_out}" | sed -n 's/^Version:[[:space:]]*//p' | head -n 1)"
core="$(echo "${_ver_out}" | sed -n 's/^Core version:[[:space:]]*//p' | head -n 1)"
[ -z "${ver}" ] && ver="$(echo "${_ver_out}" | head -n 1)"
[ -z "${ver}" ] && ver="unknown"

label="npc ${ver}"
if [ -n "${core}" ] && [ "${core}" != "${ver}" ]; then
	label="npc ${ver}（核心 ${core}）"
fi

if [ -n "${pid}" ]; then
	http_response "${label} 运行中，PID: ${pid}"
else
	http_response "${label} 未运行"
fi
