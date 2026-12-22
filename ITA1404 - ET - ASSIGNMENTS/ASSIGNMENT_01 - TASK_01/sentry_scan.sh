#!/bin/bash
# sentry_scan.sh - lab use only. Run: sudo COOKIE="PHPSESSID=xxx; security=low" ./sentry_scan.sh
set -u
TARGETS="192.168.56.10 192.168.56.20 192.168.56.30 192.168.56.40"
OUT=results_$(date +%F_%H%M); mkdir -p "$OUT"
nmap -sn $TARGETS -oA "$OUT/discovery"
nmap -sS -sV -O -p- $TARGETS -oA "$OUT/ports"
nmap -p21,139,445,3389 --script ftp-anon,smb-protocols,smb2-security-mode,smb-enum-shares,rdp-enum-encryption $TARGETS -oN "$OUT/config.txt"
dig AXFR sentrycare.lab @192.168.56.40 > "$OUT/dns_axfr.txt"
WEB=http://192.168.56.30
nikto -h $WEB -o "$OUT/nikto.txt"
nuclei -u $WEB -o "$OUT/nuclei.txt"
zaproxy -cmd -config "replacer.full_list(0).description=auth" \
  -config "replacer.full_list(0).enabled=true" \
  -config "replacer.full_list(0).matchtype=REQ_HEADER" \
  -config "replacer.full_list(0).matchstr=Cookie" \
  -config "replacer.full_list(0).replacement=${COOKIE:-}" \
  -quickurl "$WEB/vulnerabilities/sqli/?id=1&Submit=Submit" -quickout "$PWD/$OUT/zap_sqli.html"
zaproxy -cmd -config "replacer.full_list(0).description=auth" \
  -config "replacer.full_list(0).enabled=true" \
  -config "replacer.full_list(0).matchtype=REQ_HEADER" \
  -config "replacer.full_list(0).matchstr=Cookie" \
  -config "replacer.full_list(0).replacement=${COOKIE:-}" \
  -quickurl "$WEB/vulnerabilities/xss_r/?name=test" -quickout "$PWD/$OUT/zap_xss.html"
echo "Done. Now run the OpenVAS 'Full and fast' task and export CSV into $OUT"
