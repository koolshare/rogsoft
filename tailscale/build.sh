#!/bin/sh
set -eu

MODULE="tailscale"
VERSION="2.0.22"
TITLE="Tailscale"
DESCRIPTION="基于WireGuard协议的零配置内网穿透安全组网工具！"
HOME_URL="Module_tailscale.asp"
TAGS="穿透 VPN"
AUTHOR="sadog"

DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
entry=${0##*/}
PLATFORM=${entry#build_}
PLATFORM=${PLATFORM%.sh}
case "$PLATFORM" in
    hnd|qca|ipq32) bits=32 ;;
    mtk|ipq64) bits=64 ;;
    *) echo "Run a build_<platform>.sh entry point." >&2; exit 2 ;;
esac

cd "$DIR"
work=$(mktemp -d "$DIR/.tailscale-package.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
tools=${BUILD_TOOLS_ROOT:-$DIR/../../asusgo-softcenter-build}
if [ -f "$tools/build.py" ]; then
    python3 -BEs "$tools/build.py" --rule "$tools/build-rules/$MODULE.json" \
        --source "$DIR/$MODULE" --platform "$PLATFORM" --version "$VERSION" --output "$work/package.tar.gz"
elif [ -n "${BUILD_TOOLS_ROOT:-}" ]; then
    echo "Cannot find build.py in $tools" >&2
    exit 1
else
    payload=$work/$MODULE
    mkdir -p "$payload/bin"
    for item in install.sh uninstall.sh init.d res webs; do cp -a "$MODULE/$item" "$payload/"; done
    cp -a "$MODULE/scripts" "$payload/scripts"
    cp -a "$MODULE/scripts-$PLATFORM/." "$payload/scripts/"
    cp "$MODULE/bin_$bits/tailscale_monitor" "$MODULE/bin_$bits/tailscale_json" "$payload/scripts/"
    if [ "$PLATFORM" = hnd ]; then
        cp "$MODULE/bin_64/tailscale_json" "$payload/scripts/tailscale_json.arm64"
        cp "$MODULE/bin_64/tailscale.combined" "$payload/bin/tailscale.arm64"
    fi
    cp "$MODULE/bin_$bits/tailscale.combined" "$payload/bin/"
    ln -s tailscale.combined "$payload/bin/tailscale"
    ln -s tailscale.combined "$payload/bin/tailscaled"
    printf '%s\n' "$PLATFORM" > "$payload/.valid"
    printf '%s\n' "$VERSION" > "$payload/version"
    tar -czf "$work/package.tar.gz" -C "$work" "$MODULE"
fi

md5=$(md5sum "$work/package.tar.gz")
md5=${md5%% *}
mv -f -- "$work/package.tar.gz" "$MODULE.tar.gz"
printf '%s\n' "$VERSION" > "$MODULE/version"
printf '%s\n' "$VERSION" "$md5" > version
cat > config.json.js <<EOF
{
"version":"$VERSION",
"md5":"$md5",
"home_url":"$HOME_URL",
"title":"$TITLE",
"description":"$DESCRIPTION",
"tags":"$TAGS",
"author":"$AUTHOR",
"link":"",
"changelog":"",
"build_date":"$(date +%Y-%m-%d_%H:%M:%S)"
}
EOF

python3 ../softcenter/gen_install.py stage2
