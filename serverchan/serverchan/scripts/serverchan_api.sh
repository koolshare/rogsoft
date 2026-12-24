#!/bin/sh
# ServerChan SendKey 路由与推送公共函数
# 支持 Server酱 Turbo (SCT...)、Server酱³ (sctp...)、Server酱 Max (scx-...)

serverchan_build_url() {
    _sc_xtrace=0
    case "$-" in
        *x*) _sc_xtrace=1; set +x ;;
    esac

    _sc_nl='
'
    _sc_ws="$(printf ' \t\r')${_sc_nl}"
    _sc_key="$1"

    while [ -n "$_sc_key" ]; do
        case "$_sc_key" in
            [$_sc_ws]*) _sc_key="${_sc_key#?}" ;;
            *) break ;;
        esac
    done
    while [ -n "$_sc_key" ]; do
        case "$_sc_key" in
            *[$_sc_ws]) _sc_key="${_sc_key%?}" ;;
            *) break ;;
        esac
    done

    if [ -z "$_sc_key" ]; then
        echo "[ServerChan]: SendKey 不能为空，请检查配置！" >&2
        [ "$_sc_xtrace" = "1" ] && set -x
        return 2
    fi

    case "$_sc_key" in
        scx-*)
            _sc_rest="${_sc_key#scx-}"
            case "$_sc_rest" in
                *-*)
                    _sc_uid="${_sc_rest%%-*}"
                    _sc_secret="${_sc_rest#*-}"
                    ;;
                *)
                    echo "[ServerChan]: Server酱 Max SendKey 格式无效，请检查配置！" >&2
                    [ "$_sc_xtrace" = "1" ] && set -x
                    return 2
                    ;;
            esac
            case "$_sc_uid" in
                ""|0*|*[!0-9]*)
                    echo "[ServerChan]: Server酱 Max SendKey 格式无效，请检查配置！" >&2
                    [ "$_sc_xtrace" = "1" ] && set -x
                    return 2
                    ;;
            esac
            if [ "${#_sc_uid}" -gt 20 ]; then
                echo "[ServerChan]: Server酱 Max SendKey 格式无效，请检查配置！" >&2
                [ "$_sc_xtrace" = "1" ] && set -x
                return 2
            fi
            case "$_sc_secret" in
                ""|*"${_sc_nl}"*)
                    echo "[ServerChan]: Server酱 Max SendKey 格式无效，请检查配置！" >&2
                    [ "$_sc_xtrace" = "1" ] && set -x
                    return 2
                    ;;
            esac
            printf 'https://%s.max.ft07.com/%s.send\n' "$_sc_uid" "$_sc_key"
            ;;
        sctp*)
            _sc_rest="${_sc_key#sctp}"
            case "$_sc_rest" in
                *t*)
                    _sc_uid="${_sc_rest%%t*}"
                    ;;
                *)
                    echo "[ServerChan]: Server酱³ SendKey 格式无效，请检查配置！" >&2
                    [ "$_sc_xtrace" = "1" ] && set -x
                    return 2
                    ;;
            esac
            case "$_sc_uid" in
                ""|*[!0-9]*)
                    echo "[ServerChan]: Server酱³ SendKey 格式无效，请检查配置！" >&2
                    [ "$_sc_xtrace" = "1" ] && set -x
                    return 2
                    ;;
            esac
            printf 'https://%s.push.ft07.com/send/%s.send\n' "$_sc_uid" "$_sc_key"
            ;;
        *)
            printf 'https://sctapi.ftqq.com/%s.send\n' "$_sc_key"
            ;;
    esac

    [ "$_sc_xtrace" = "1" ] && set -x
    return 0
}

serverchan_response_ok() {
    _sc_resp="$1"
    [ -n "$_sc_resp" ] || return 1
    printf '%s' "$_sc_resp" | grep -Eq '"code"[[:space:]]*:[[:space:]]*0([,[:space:]}]|$)|"errno"[[:space:]]*:[[:space:]]*0([,[:space:]}]|$)' && return 0
    printf '%s' "$_sc_resp" | grep -qi '"error"[[:space:]]*:[[:space:]]*"success"' && return 0
    return 1
}

serverchan_send() {
    _sc_send_xtrace=0
    case "$-" in
        *x*) _sc_send_xtrace=1; set +x ;;
    esac

    _sc_send_key="$1"
    _sc_send_title="$2"
    _sc_send_desp="$3"
    _sc_send_url=""
    _sc_send_resp=""
    _sc_send_rc=0

    _sc_send_url="$(serverchan_build_url "$_sc_send_key")"
    _sc_send_rc=$?
    if [ "$_sc_send_rc" -ne 0 ] || [ -z "$_sc_send_url" ]; then
        [ "$_sc_send_xtrace" = "1" ] && set -x
        return 2
    fi

    if command -v curl >/dev/null 2>&1; then
        _sc_send_resp="$(curl -sS -k --connect-timeout 10 -m 30 -X POST \
            --data-urlencode "title=${_sc_send_title}" \
            --data-urlencode "desp=${_sc_send_desp}" \
            "${_sc_send_url}" 2>/dev/null)"
        _sc_send_rc=$?
    elif command -v wget >/dev/null 2>&1; then
        _sc_send_resp="$(wget --no-check-certificate --timeout=30 \
            --post-data "title=${_sc_send_title}&desp=${_sc_send_desp}" \
            -qO- "${_sc_send_url}" 2>/dev/null)"
        _sc_send_rc=$?
    else
        echo "[ServerChan]: 未找到 curl 或 wget，无法发送推送！" >&2
        [ "$_sc_send_xtrace" = "1" ] && set -x
        return 1
    fi

    if [ "$_sc_send_rc" -ne 0 ]; then
        [ "$_sc_send_xtrace" = "1" ] && set -x
        return 1
    fi

    if serverchan_response_ok "$_sc_send_resp"; then
        [ "$_sc_send_xtrace" = "1" ] && set -x
        return 0
    fi

    [ "$_sc_send_xtrace" = "1" ] && set -x
    return 1
}
