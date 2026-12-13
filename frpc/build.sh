#!/bin/sh
set -e

# build script for rogsoft project

MODULE="frpc"
VERSION="3.1"
TITLE="frpc内网穿透"
DESCRIPTION="支持多种协议的内网穿透软件"
HOME_URL="Module_frpc.asp"
TAGS="网络 穿透"
AUTHOR="clang"
LINK="https://github.com/fatedier/frp"
CHANGELOG="深度适配 ASUSWRT / ROG / TS（天选）/ TUF 四套原生主题及 UI4 浅色主题（对齐官方 SDN.asp 与 Module_portalbitrate.asp 视觉规范：ROG 锐角与红白/蓝红渐变 HUD 边角、TUF 战术灰黑与 #FF9E1B 橙金角标、TS 天选通透黑曜石与 #2ED9C3 薄荷青色系、ASUSWRT 经典暗灰蓝圆角）；核心 frpc v0.72.1。"

DIR="$(cd "$(dirname "$0")" && pwd)"

if [ "$1" = "update" ]; then
	exec sh "${DIR}/update_bins.sh"
fi

PLATFORM="$1"
if [ -z "${PLATFORM}" ]; then
	ME=$(basename "$0")
	PLATFORM=$(echo "${ME}" | awk -F"." '{print $1}' | sed 's/build_//g')
	if [ "${ME}" = "build.sh" ]; then
		echo "build error! please run: sh build_hnd.sh|build_mtk.sh|build_qca.sh|build_ipq32.sh|build_ipq64.sh"
		exit 1
	fi
fi

do_build() {
	rm -rf "${DIR}/${MODULE}.tar.gz"
	rm -rf "${DIR}/build" && mkdir -p "${DIR}/build"

	# prepare build tree
	cp -rf "${DIR}/${MODULE}" "${DIR}/build/"
	echo "${PLATFORM}" >"${DIR}/build/${MODULE}/.valid"
	echo "${VERSION}" >"${DIR}/build/${MODULE}/version"

	# shrink package: keep only one binary and name it "frpc"
	rm -f "${DIR}/build/${MODULE}/bin/"*
	case "${PLATFORM}" in
		hnd|qca|ipq32)
			cp -f "${DIR}/${MODULE}/bin/frpc-arm" "${DIR}/build/${MODULE}/bin/frpc"
			;;
		mtk|ipq64)
			cp -f "${DIR}/${MODULE}/bin/frpc-arm64" "${DIR}/build/${MODULE}/bin/frpc"
			;;
		*)
			cp -f "${DIR}/${MODULE}/bin/frpc-arm" "${DIR}/build/${MODULE}/bin/frpc"
			;;
	esac
	chmod 755 "${DIR}/build/${MODULE}/bin/frpc"

	# pack
	( cd "${DIR}/build" && tar -zcf "${MODULE}.tar.gz" "${MODULE}" )
	mv -f "${DIR}/build/${MODULE}.tar.gz" "${DIR}/"
	rm -rf "${DIR}/build"

	md5value=$(md5sum "${DIR}/${MODULE}.tar.gz" | tr " " "\n" | sed -n 1p)

	cat >"${DIR}/version" <<-EOF
	${VERSION}
	${md5value}
	EOF

	DATE=$(date +%Y-%m-%d_%H:%M:%S)
	cat >"${DIR}/config.json.js" <<-EOF
	{
	"version":"${VERSION}",
	"md5":"${md5value}",
	"home_url":"${HOME_URL}",
	"title":"${TITLE}",
	"description":"${DESCRIPTION}",
	"tags":"${TAGS}",
	"author":"${AUTHOR}",
	"link":"${LINK}",
	"changelog":"${CHANGELOG}",
	"build_date":"${DATE}"
	}
	EOF

	# update app.json.js
	python "${DIR}/../softcenter/gen_install.py" stage2
}

do_build
