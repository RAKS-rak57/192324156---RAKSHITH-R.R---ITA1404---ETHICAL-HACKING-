#!/bin/bash
cd "$(dirname "$0")"; O=../outputs
{ echo '$ traceroute -n 10.0.3.2'; traceroute -n -w1 -q1 10.0.3.2
  echo; echo '$ traceroute -n -I (ICMP) 10.0.3.2'; traceroute -n -I -w1 -q1 10.0.3.2
  echo; echo '$ mtr -n -r -c 3 10.0.3.2'; mtr -n -r -c3 10.0.3.2
  echo; echo '$ traceroute -n to the web and ftp hosts (same route)'; traceroute -n -w1 -q1 10.0.1.2
} > $O/A_traceroute.txt 2>&1

{ echo '$ nmap -sn --traceroute 10.0.1.0/30 10.0.2.0/30 10.0.3.0/30 -R'
  nmap -n -sn --traceroute 10.0.1.1-2 10.0.2.1-2 10.0.3.1-2 2>&1
  echo; echo '$ nmap -O -p21,80 10.0.3.2'
  nmap -n -O -p21,80 10.0.3.2 2>&1
  echo; echo '$ nmap -O edge and core (routers)'
  nmap -n -O 10.0.1.2 10.0.2.2 2>&1
} > $O/B_nmap_topology.txt 2>&1

# Passive: capture ARP while scanner talks to each hop, and a broadcast asset announcer
rm -f /tmp/passive.pcap
tcpdump -i v-sea -w /tmp/passive.pcap arp or udp port 9999 >/tmp/pcap.log 2>&1 &
TD=$!
ip netns exec edge python3 -c "
import socket,time
s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM);s.setsockopt(socket.SOL_SOCKET,socket.SO_BROADCAST,1)
for _ in range(4):
    s.sendto(b'ASSET edge-router 10.0.1.2,10.0.2.1',('255.255.255.255',9999));time.sleep(0.3)
" &
ip netns exec target python3 -c "
import socket,time
s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM);s.setsockopt(socket.SOL_SOCKET,socket.SO_BROADCAST,1)
for _ in range(4):
    s.sendto(b'ASSET sentrycare-web 10.0.3.2 services=http,ftp',('255.255.255.255',9999));time.sleep(0.3)
" &
LISTEN=$(python3 -c "
import socket,json,time
s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM);s.setsockopt(socket.SOL_SOCKET,socket.SO_BROADCAST,1);s.bind(('0.0.0.0',9999));s.settimeout(3)
seen=set()
t0=time.time()
while time.time()-t0<3:
    try:
        d,a=s.recvfrom(200);seen.add((a[0],d.decode()))
    except socket.timeout: break
for a,d in sorted(seen): print(a,'->',d)
")
arping -c2 -I v-sea 10.0.1.2 >/dev/null 2>&1
sleep 1; kill $TD 2>/dev/null; wait $TD 2>/dev/null
{ echo '$ passive broadcast asset announcements received (3s window)'; echo "$LISTEN"
  echo; echo '$ ARP entries learned without any active probing'; ip neigh show | grep -v FAILED
  echo; echo '$ tcpdump summary of captured frames'; tcpdump -n -r /tmp/passive.pcap 2>/dev/null
} > $O/C_passive.txt 2>&1

# ICMP blocked at target firewall, then re-run A and B
ip netns exec target iptables -I INPUT -p icmp -j DROP
ip netns exec core iptables -I FORWARD -p icmp -d 10.0.3.2 -j DROP
{ echo '$ With ICMP blocked at the target firewall:'
  echo; echo '$ traceroute -n 10.0.3.2'; traceroute -n -w1 -q1 10.0.3.2
  echo; echo '$ traceroute -n -T -p 80 (TCP SYN mode) 10.0.3.2'; traceroute -n -T -p 80 -w1 -q1 10.0.3.2
  echo; echo '$ mtr -n -r -c 3 10.0.3.2'; mtr -n -r -c3 10.0.3.2
  echo; echo '$ nmap -sn (ICMP-based host discovery) 10.0.3.2'; nmap -n -sn 10.0.3.2
  echo; echo '$ nmap -Pn -O -p21,80 (fallback: skip ping, probe known port) 10.0.3.2'; nmap -n -Pn -O -p21,80 10.0.3.2
} > $O/D_icmp_blocked.txt 2>&1
ip netns exec target iptables -D INPUT -p icmp -j DROP
ip netns exec core iptables -D FORWARD -p icmp -d 10.0.3.2 -j DROP
echo DONE
