#!/bin/bash
# Usage: sudo ./scans.sh   (after setup_lab.sh)
cd "$(dirname "$0")"; O=../outputs; mkdir -p $O; T=192.168.56.10
TP=21,22,23,25,53,80,139,443,445,3389,8080
nmap -n -sT -p $TP --reason $T -oN $O/A_connect.txt >/dev/null
nmap -n -sS -p $TP --reason $T -oN $O/B_syn.txt >/dev/null
nmap -n -sU -p 53,67,69,123,137,161,500,1900 --reason $T -oN $O/C_udp.txt >/dev/null
for t in 2 3 4; do nmap -n -sS -T$t --top-ports 200 $T -oN $O/timing_T$t.txt >/dev/null; done
for s in sT sS; do
  tcpdump -i veth-a -w $O/$s.pcap "tcp port 80" 2>/dev/null & P=$!; sleep 1
  nmap -n -$s -Pn -p 80 $T >/dev/null; sleep 1; kill $P; wait $P
  tshark -r $O/$s.pcap > $O/packets_$s.txt 2>/dev/null
done
# firewall that logs every new connection attempt
N="ip netns exec target"
$N iptables -I INPUT -p tcp --syn -j NFLOG --nflog-group 5
$N tcpdump -n -i nflog:5 -w /tmp/fw.pcap 2>/dev/null & P=$!; sleep 1
nmap -n -sS -Pn -p 21,80,445 $T >/dev/null; sleep 2; pkill -INT -f "nflog:5"; wait $P
tcpdump -n -r /tmp/fw.pcap > $O/firewall_log.txt 2>/dev/null
$N iptables -D INPUT -p tcp --syn -j NFLOG --nflog-group 5
echo '$ nmap -sS (as unprivileged user)' > $O/privilege.txt
setpriv --reuid=65534 --regid=65534 --clear-groups nmap -n -sS -p 80 $T >> $O/privilege.txt 2>&1
# 10% packet loss in each direction
L="-m statistic --mode random --probability 0.10 -j DROP"
iptables -I INPUT -i veth-a $L; $N iptables -I INPUT -i veth-t $L
echo "max_retries trials open_found expected avg_seconds" > $O/loss.txt
for r in 0 1 3 6; do found=0; s=$(date +%s.%N)
  for i in $(seq 10); do n=$(nmap -n -Pn -sU -p 53,123,161 --max-retries $r $T | grep -cE '/udp +open +'); found=$((found+n)); done
  echo "$r 10 $found 30 $(echo "($(date +%s.%N)-$s)/10" | bc -l | cut -c1-5)" >> $O/loss.txt
done
iptables -D INPUT -i veth-a $L; $N iptables -D INPUT -i veth-t $L
