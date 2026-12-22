#!/bin/bash
# Self-contained demo on 127.0.0.1 only. Needs: nmap, php-cli, pyftpdlib
cd "$(dirname "$0")"; mkdir -p /tmp/labftp
python3 -m pyftpdlib -i 127.0.0.1 -p 2121 -d /tmp/labftp >/dev/null 2>&1 & F=$!
php -S 127.0.0.1:8080 -t . >/dev/null 2>&1 & W=$!
sleep 2
run(){ echo "\$ $*"; "$@" 2>&1; echo; }
case "$1" in
 1) run nmap -sV -p 2121,8080 127.0.0.1;;
 2) run nmap -sV -p 2121 --script +ftp-anon 127.0.0.1;;
 3) run curl -si "http://127.0.0.1:8080/records.php?id=101"; run curl -si "http://127.0.0.1:8080/records.php?id=102";;
 4) run nikto -h http://127.0.0.1:8080 -maxtime 60;;
esac
kill $F $W
