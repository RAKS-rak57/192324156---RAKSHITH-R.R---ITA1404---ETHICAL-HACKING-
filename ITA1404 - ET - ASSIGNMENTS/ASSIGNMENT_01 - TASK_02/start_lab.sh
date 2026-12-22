#!/bin/bash
# Demo replica on 127.0.0.1 only. Needs: bind9, pyftpdlib, python3
cd "$(dirname "$0")"; cp zone.db named.conf /tmp/; mkdir -p /tmp/labftp
named -c /tmp/named.conf -g >/tmp/named.log 2>&1 &
python3 -m http.server 8080 -b 127.0.0.1 -d web >/tmp/web.log 2>&1 &
python3 -m pyftpdlib -i 127.0.0.1 -p 2121 -d /tmp/labftp >/tmp/ftp.log 2>&1 &
sleep 3
