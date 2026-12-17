#!/bin/sh

. /koolshare/scripts/base.sh
NEW_PATH=$(echo $PATH | sed 's/:\/opt\/bin//g' | sed 's/:\/opt\/sbin//g' | sed 's/:\/opt\/usr\/bin//g'| sed 's/:\/opt\/usr\/sbin//g')
export PATH="${NEW_PATH}"

echo tailscale status > /tmp/upload/tailscale_status.txt
echo "" >> /tmp/upload/tailscale_status.txt
tailscale status >> /tmp/upload/tailscale_status.txt 2>&1

http_response $1
