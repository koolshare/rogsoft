#!/bin/sh
. /koolshare/scripts/base.sh
alias echo_date='echo 【$(TZ=UTC-8 date -R +%Y年%m月%d日\ %X)】:'

echo_date "删除tailscale插件相关文件！"
if [ -x /koolshare/scripts/tailscale_config.sh ]; then /koolshare/scripts/tailscale_config.sh stop; fi
/koolshare/scripts/tailscale_monctl.sh stop 2>/dev/null
rm -f /koolshare/scripts/tailscale_monitor /koolshare/scripts/tailscale_monctl.sh /koolshare/res/tailscale-monitor.js
dbus remove tailscale_monitor_selection
rm -f /tmp/tailscaled.pid /tmp/.tailscaled-previous.log /tmp/upload/tailscale_log.txt /tmp/upload/tailscaled_log.txt /tmp/upload/tailscale_status.txt /tmp/upload/tailscale_netcheck.txt
rm -f /koolshare/bin/tailscale /koolshare/bin/tailscaled /koolshare/bin/tailscale.combined
rm -rf /koolshare/res/icon-tailscale.png >/dev/null 2>&1
for script in config json mem prefix fettle ncheck status tsnets; do
		rm -f "/koolshare/scripts/tailscale_$script" "/koolshare/scripts/tailscale_$script.sh"
	done
rm -rf /koolshare/scripts/uninstall_tailscale.sh >/dev/null 2>&1
rm -rf /koolshare/webs/Module_tailscale.asp >/dev/null 2>&1
rm -f /koolshare/init.d/N96tailscale.sh /koolshare/init.d/S96tailscale.sh

echo_date "tailscale插件卸载成功！"
echo_date "-------------------------------------------"
echo_date "卸载保留了tailscale配置文件夹: /koolshare/configs/tailscale"
echo_date "如果你希望重装tailscale插件后，完全重新配置tailscale"
echo_date "请重装插件前手动删除文件夹/koolshare/configs/tailscale"
echo_date "-------------------------------------------"
