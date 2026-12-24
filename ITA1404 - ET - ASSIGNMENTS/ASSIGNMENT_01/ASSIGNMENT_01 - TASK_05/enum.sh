#!/bin/bash
cd "$(dirname "$0")"; O=../outputs; T=192.168.56.10
t(){ s=$(date +%s.%N); "$@"; echo "$(echo "$(date +%s.%N)-$s"|bc)" ; }
manual(){
 for p in 21 2121; do echo "\$ nc $T $p"; echo QUIT | timeout 5 nc -q 2 $T $p | head -3; done
 for p in 80 8080 8081; do echo "\$ HEAD / on $p"; printf 'HEAD / HTTP/1.0\r\n\r\n' | timeout 5 nc -q 2 $T $p | grep -E '^(HTTP|Server|X-Powered|Host)'; done
 echo '$ dig version.bind CH TXT'; dig @$T version.bind CH TXT +short
 for p in 123 161; do echo "\$ nc -u $T $p"; echo hi | timeout 3 nc -u -w 1 $T $p; echo; done
}
s=$(date +%s.%N); manual > $O/manual.txt 2>&1; echo "manual $(echo "$(date +%s.%N)-$s"|bc)" > $O/times.txt
s=$(date +%s.%N); nmap -n -sV -p 21,53,80,2121,8080,8081 $T -oN $O/sv.txt >/dev/null; nmap -n -sU -sV -p 53,123,161 $T -oN $O/sv_udp.txt >/dev/null; echo "sV $(echo "$(date +%s.%N)-$s"|bc)" >> $O/times.txt
s=$(date +%s.%N); nmap -n -sV --script ftp-anon,ftp-syst,http-title,http-server-header,http-enum,dns-nsid,banner -p 21,53,80,2121,8080,8081 $T -oN $O/nse.txt >/dev/null; echo "NSE $(echo "$(date +%s.%N)-$s"|bc)" >> $O/times.txt
