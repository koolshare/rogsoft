#!/bin/sh
set -e

# build script for rogsoft project

MODULE="gostun"
VERSION="1.6"
TITLE="ZigSTUN NAT检测"
DESCRIPTION="本机NAT类型检测工具，测得你路由网络的NAT类型上限"
HOME_URL="Module_gostun.asp"
TAGS="网络 工具"
AUTHOR="sadog"
LINK="https://github.com/koolshare/rogsoft/tree/master/gostun"
CHANGELOG=""

DIR="$(cd "$(dirname "$0")" && pwd)"

PLATFORM="$1"
if [ -z "${PLATFORM}" ]; then
	ME=$(basename "$0")
	PLATFORM=$(echo "${ME}" | awk -F"." '{print $1}' | sed 's/build_//g')
	if [ "${ME}" = "build.sh" ]; then
		echo "build error! please run: sh build_hnd.sh|build_mtk.sh|build_qca.sh|build_ipq32.sh|build_ipq64.sh"
		exit 1
	fi
fi

pack_standalone() (
	# Support developer checkouts that contain only rogsoft.
	work=$(mktemp -d "$DIR/.gostun-build.XXXXXX") || exit 1
	trap 'rm -rf -- "$work"' EXIT
	payload="$work/$MODULE"
	mkdir -p "$payload/bin"
	for item in install.sh uninstall.sh res scripts webs LICENSE.zigstun; do
		cp -a "$DIR/$MODULE/$item" "$payload/"
	done
	case "$PLATFORM" in
		hnd) set -- armv7a aarch64 ;;
		qca) set -- armv5te ;;
		ipq32) set -- armv7hf ;;
		mtk|ipq64) set -- aarch64 ;;
		*) echo "unsupported platform: $PLATFORM" >&2; exit 1 ;;
	esac
	for arch do
		name=zigstun
		[ "$PLATFORM" != hnd ] || name="zigstun-$arch"
		install -m 755 "$DIR/$MODULE/bin/zigstun-$arch" "$payload/bin/$name"
	done
	printf '%s\n' "$PLATFORM" > "$payload/.valid"
	printf '%s\n' "$VERSION" > "$payload/version"
	(cd "$work" && tar -zcf package.tar.gz "$MODULE")
	mv -f "$work/package.tar.gz" "$DIR/$MODULE.tar.gz"
)


do_build() {
	TOOLS="${BUILD_TOOLS_ROOT:-$DIR/../../asusgo-softcenter-build}"
	if [ -f "$TOOLS/build.py" ]; then
		python3 -BEs "$TOOLS/build.py" --rule "$TOOLS/build-rules/$MODULE.json" \
			--source "$DIR/$MODULE" --platform "$PLATFORM" --version "$VERSION" \
			--output "$DIR/$MODULE.tar.gz"
	elif [ -n "$BUILD_TOOLS_ROOT" ]; then
		echo "build.py not found in $BUILD_TOOLS_ROOT" >&2
		return 1
	else
		pack_standalone
	fi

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
