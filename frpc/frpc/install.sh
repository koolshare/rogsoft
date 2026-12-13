#!/bin/sh
. /koolshare/scripts/base.sh
alias echo_date='echo 【$(TZ=UTC-8 date -R +%Y年%m月%d日\ %X)】:'

DIR="$(cd "$(dirname "$0")" && pwd)"
module="${DIR##*/}"

install_now() {
	local TITLE="frpc内网穿透"
	local DESCR="支持多种协议的内网穿透软件"
	local PLVER="$(tr -d ' \r\n' < "${DIR}/version" 2>/dev/null)"
	[ -n "${PLVER}" ] || PLVER="3.1"

	if [ ! -f "${DIR}/bin/${module}" ]; then
		echo_date "错误：安装包缺少 bin/${module} 二进制文件！"
		exit 1
	fi

	# 保留原运行状态，先将新二进制拷至临时文件
	local ENABLE="$(dbus get ${module}_enable 2>/dev/null)"
	mkdir -p /koolshare/bin /koolshare/scripts /koolshare/webs /koolshare/res /tmp/upload

	if ! cp -fp "${DIR}/bin/${module}" "/koolshare/bin/${module}.new" || ! chmod 0755 "/koolshare/bin/${module}.new"; then
		rm -f "/koolshare/bin/${module}.new"
		echo_date "错误：复制 ${module} 二进制失败（请检查 JFFS 剩余空间）！"
		exit 1
	fi

	# 升级前停止旧进程，避免 ETXTBSY
	if pidof frpc >/dev/null 2>&1; then
		echo_date "安装前先停止 ${TITLE} 进程，以保证更新成功..."
		killall frpc >/dev/null 2>&1 || true
		sleep 1
	fi

	if ! mv -f "/koolshare/bin/${module}.new" "/koolshare/bin/${module}"; then
		rm -f "/koolshare/bin/${module}.new"
		echo_date "错误：替换 /koolshare/bin/${module} 失败！"
		exit 1
	fi

	echo_date "安装插件脚本与页面文件..."
	cp -rf "${DIR}/res/"* /koolshare/res/ && \
	cp -rf "${DIR}/scripts/"* /koolshare/scripts/ && \
	cp -rf "${DIR}/webs/"* /koolshare/webs/ && \
	cp -rf "${DIR}/uninstall.sh" "/koolshare/scripts/uninstall_${module}.sh" || {
		echo_date "错误：复制插件资源文件失败！"
		exit 1
	}

	chmod 0755 /koolshare/bin/${module} /koolshare/scripts/${module}_*.sh "/koolshare/scripts/uninstall_${module}.sh" 2>/dev/null || true
	chmod 0644 "/koolshare/webs/Module_${module}.asp" "/koolshare/res/icon-${module}.png" 2>/dev/null || true

	local BINVER="$(/koolshare/bin/${module} -v 2>/dev/null | head -n 1)"
	echo_date "已安装 frpc 核心版本：${BINVER:-unknown}"

	echo_date "写入软件中心元数据..."
	dbus set ${module}_version="${PLVER}"
	[ -n "${BINVER}" ] && dbus set ${module}_client_version="${BINVER}"
	dbus set softcenter_module_${module}_version="${PLVER}"
	dbus set softcenter_module_${module}_install="1"
	dbus set softcenter_module_${module}_name="${module}"
	dbus set softcenter_module_${module}_title="${TITLE}"
	dbus set softcenter_module_${module}_description="${DESCR}"

	if [ "${ENABLE}" = "1" ] && [ -x "/koolshare/scripts/frpc_config.sh" ]; then
		echo_date "安装完毕，重新启用 ${TITLE} 插件（保留原有配置）..."
		sh /koolshare/scripts/frpc_config.sh start </dev/null >/dev/null 2>&1 || true
	fi

	sync
	echo_date "${TITLE} 插件 v${PLVER}（frpc ${BINVER:-0.72.1}）安装完毕！"
}

install_now
rm -rf "/tmp/${module}"* >/dev/null 2>&1
exit 0
