#!/bin/sh
# Build the legacy software center using the platform-specific entry point.
set -eu
umask 022

VERSION=1.9.31
entry=${0##*/}
case "$entry" in
    build_*.sh) platform=${entry#build_}; platform=${platform%.sh} ;;
    *) echo "Use a platform entry point such as build_hnd.sh" >&2; exit 1 ;;
esac
cd "$(dirname "$0")"
if [ ! -d "softcenter/bin-$platform" ]; then
    echo "Missing platform binaries: softcenter/bin-$platform" >&2
    exit 1
fi

stage=$(mktemp -d .softcenter-build.XXXXXXXX)
trap 'rm -rf -- "$stage"' EXIT
printf '%s\n' "$VERSION" > softcenter/.soft_ver
python3 ./gen_install.py stage1

echo "Building softcenter $VERSION for $platform"
cp -R -- softcenter "$stage/"
payload="$stage/softcenter"
printf '%s\n' "$platform" > "$payload/.valid"
cp -Rf -- "$payload/bin-$platform/"* "$payload/bin/"
rm -rf -- "$payload"/bin-*
python3 ../koolcenter/create_deterministic_tar.py "$payload" "$stage/softcenter.tar.gz"
mv -f -- "$stage/softcenter.tar.gz" softcenter.tar.gz

md5value=$(md5sum softcenter.tar.gz)
md5value=${md5value%% *}
printf '%s\n' "$VERSION" "$md5value" > version
cat > config.json.js <<EOF
{
"version":"$VERSION",
"md5":"$md5value"
}
EOF
python3 ./gen_install.py stage2

while IFS= read -r path; do
    rm -f -- "$path"
done < to_remove.txt
rm -f -- to_remove.txt
cat version
