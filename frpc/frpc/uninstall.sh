#!/bin/sh
export KSROOT=/koolshare
. "$KSROOT/scripts/base.sh"

killall frpc >/dev/null 2>&1 || true
cru d frpc_monitor >/dev/null 2>&1 || true
find /koolshare/init.d/ -name "*frpc*" -exec rm -rf {} \; >/dev/null 2>&1 || true

rm -f \
	/koolshare/res/icon-frpc.png \
	/koolshare/bin/frpc \
	/koolshare/bin/frpc.new \
	/koolshare/scripts/frpc_config.sh \
	/koolshare/scripts/frpc_status.sh \
	/koolshare/webs/Module_frpc.asp \
	/koolshare/scripts/uninstall_frpc.sh \
	/var/run/frpc.pid \
	/tmp/upload/.frpc.ini \
	/tmp/upload/.frpc.toml \
	/tmp/upload/.frpc.yaml \
	/tmp/upload/.frpc.json \
	/tmp/upload/.frpc_stcp.ini \
	/tmp/upload/.frpc_stcp.toml \
	/tmp/upload/frpc_status.json \
	/tmp/upload/frpc_submit_log.txt \
	/tmp/upload/frpc_run_log.txt \
	/tmp/upload/frpc_profiles.json \
	/tmp/upload/frpc_profile_detail.json
rm -rf /tmp/upload/frpc_conf.d

for field in name title description version install md5; do
	dbus remove "softcenter_module_frpc_${field}" >/dev/null 2>&1 || true
done

sync
