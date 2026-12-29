#!/bin/sh
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"
PY="$(command -v python3 2>/dev/null || command -v python)"
UPX_BIN="${UPX_BIN:-$(command -v upx 2>/dev/null || echo /home/sadog/project/upx/upx-5.0.2)}"

if [ ! -x "${UPX_BIN}" ]; then
	echo "upx not found or not executable: ${UPX_BIN}"
	exit 1
fi

# GITHUB_TOKEN is optional, but avoids the 60 req/h anonymous api rate limit
github_get() {
	if [ -n "${GITHUB_TOKEN}" ]; then
		curl -fsSL -H "Authorization: token ${GITHUB_TOKEN}" "$@"
	else
		curl -fsSL "$@"
	fi
}

tmp="$(mktemp -d)"
cleanup() {
	rm -rf "${tmp}"
}
trap cleanup EXIT

tag="$(github_get https://api.github.com/repos/yisier/nps/releases/latest | ${PY} -c 'import sys,json; print(json.load(sys.stdin).get("tag_name",""))')"
if [ -z "${tag}" ]; then
	echo "failed to detect latest nps release tag"
	exit 1
fi

arm_url="https://github.com/yisier/nps/releases/download/${tag}/linux_arm_v7_client.tar.gz"
arm64_url="https://github.com/yisier/nps/releases/download/${tag}/linux_arm64_client.tar.gz"

echo "tag: ${tag}"
echo "downloading: ${arm_url}"
github_get -o "${tmp}/arm.tar.gz" "${arm_url}"
echo "downloading: ${arm64_url}"
github_get -o "${tmp}/arm64.tar.gz" "${arm64_url}"

mkdir -p "${tmp}/arm" "${tmp}/arm64"
tar -zxf "${tmp}/arm.tar.gz" -C "${tmp}/arm"
tar -zxf "${tmp}/arm64.tar.gz" -C "${tmp}/arm64"

if [ ! -f "${tmp}/arm/npc" ] || [ ! -f "${tmp}/arm64/npc" ]; then
	echo "npc binary not found in release archives"
	exit 1
fi

cp -f "${tmp}/arm/npc" "${DIR}/npc/bin/npc-arm"
cp -f "${tmp}/arm64/npc" "${DIR}/npc/bin/npc-arm64"
chmod 755 "${DIR}/npc/bin/npc-arm" "${DIR}/npc/bin/npc-arm64"

echo "compressing with upx: --lzma --brute"
"${UPX_BIN}" --no-backup --lzma --brute "${DIR}/npc/bin/npc-arm" >/dev/null
"${UPX_BIN}" --no-backup --lzma --brute "${DIR}/npc/bin/npc-arm64" >/dev/null

echo "done: ${DIR}/npc/bin/npc-arm"
echo "done: ${DIR}/npc/bin/npc-arm64"
