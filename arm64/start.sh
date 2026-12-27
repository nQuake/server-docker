#!/bin/sh
set -eu
umask 077
resolve() {
    addr=$(getent ahostsv4 "$1" | awk 'NR==1 {print $1}')
    test -n "$addr" || exit 1
    printf '%s' "$addr"
}
reverse_key() {
    key=$(cat /run/secrets/reverse)
    case "$key" in *[!a-f0-9A-F]*) exit 1 ;; esac
    test "${#key}" -eq 64
    printf 'qtv_reverse_secret "%s"\n' "$key"
}
case "$1" in
    mvdsv)
        test -s /data/pak0.pak && test -s /data/dm4.bsp || exit 1
        mkdir -p id1 qw/maps ktx/bots/maps ktx/demos
        ln -sf /data/pak0.pak id1/pak0.pak
        ln -sf /data/dm4.bsp qw/maps/dm4.bsp
        ln -sf /opt/qwprogs.so ktx/qwprogs.so
        ln -sf /opt/dm4.bot ktx/bots/maps/dm4.bot
        cat /opt/server.cfg > ktx/server.cfg
        tv=$(resolve qtv)
        printf 'qtv_reverse_address "%s:28000"\n' "$tv" >> ktx/server.cfg
        reverse_key >> ktx/server.cfg
        exec /opt/mvdsv -ip 0.0.0.0 -port 27500 -game ktx -progtype 1 -noconinput +map dm4
        ;;
    qtv)
        case "$QW_BIND" in ''|*[!0-9.]*|0.0.0.0) exit 1 ;; esac
        case "$QTV_PORT" in ''|*[!0-9]*) exit 1 ;; esac
        mkdir -p demos
        ln -sfn /opt/web qtv
        cat /opt/qtv.cfg > qtv.cfg
        printf 'address "%s:%s"\n' "$QW_BIND" "$QTV_PORT" >> qtv.cfg
        reverse_key >> qtv.cfg
        exec /opt/qtv
        ;;
    qwfwd)
        QW_GAME_IP=$(resolve mvdsv)
        export QW_GAME_IP
        printf 'set net_ip6 ""\nset masters ""\nset masters_heartbeat 0\nset masters_query 0\nwhitelistadd %s\n' "$QW_GAME_IP" > qwfwd.cfg
        printf '// Empty ban list\n' > qwfwd_listip.cfg
        exec /opt/qwfwd 30000 0.0.0.0
        ;;
    *) exit 2 ;;
esac
