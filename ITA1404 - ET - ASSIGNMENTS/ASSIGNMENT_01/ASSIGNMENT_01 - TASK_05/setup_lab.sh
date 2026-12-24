#!/bin/bash
# Run as root on your own Linux VM. Creates an isolated target 192.168.56.10
cd "$(dirname "$0")"
ip netns add target
ip link add veth-a type veth peer name veth-t
ip link set veth-t netns target
ip addr add 192.168.56.1/24 dev veth-a; ip link set veth-a up
N="ip netns exec target"
$N ip addr add 192.168.56.10/24 dev veth-t; $N ip link set veth-t up; $N ip link set lo up
mkdir -p /tmp/ftp /tmp/web; echo 'SentryCare lab portal' > /tmp/web/index.html
$N python3 -m http.server 80 -d /tmp/web >/dev/null 2>&1 &
$N python3 -m http.server 8080 -d /tmp/web >/dev/null 2>&1 &
$N python3 -m pyftpdlib -p 21 -d /tmp/ftp >/dev/null 2>&1 &
cp zone.db named.conf /tmp/; $N named -c /tmp/named.conf -g >/tmp/named.log 2>&1 &
$N python3 udp_srv.py &
$N iptables -A INPUT -p tcp -m multiport --dports 445,3389 -j DROP
sleep 3
