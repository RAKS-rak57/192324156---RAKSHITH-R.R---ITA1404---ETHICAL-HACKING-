#!/bin/bash
# 3-hop lab: scanner(host) -- edge -- core -- target. Run as root.
set -e
for n in edge core target; do ip netns del $n >/dev/null 2>&1 || true; done
for v in v-sea v-eca v-cta; do ip link del $v >/dev/null 2>&1 || true; done
ip netns add edge; ip netns add core; ip netns add target
ip link add v-sea type veth peer name v-seb; ip link set v-seb netns edge
ip link add v-eca type veth peer name v-ecb; ip link set v-eca netns edge; ip link set v-ecb netns core
ip link add v-cta type veth peer name v-ctb; ip link set v-cta netns core; ip link set v-ctb netns target
ip addr add 10.0.1.1/30 dev v-sea; ip link set v-sea up
ip netns exec edge ip addr add 10.0.1.2/30 dev v-seb; ip netns exec edge ip link set v-seb up
ip netns exec edge ip addr add 10.0.2.1/30 dev v-eca; ip netns exec edge ip link set v-eca up
ip netns exec core ip addr add 10.0.2.2/30 dev v-ecb; ip netns exec core ip link set v-ecb up
ip netns exec core ip addr add 10.0.3.1/30 dev v-cta; ip netns exec core ip link set v-cta up
ip netns exec target ip addr add 10.0.3.2/30 dev v-ctb; ip netns exec target ip link set v-ctb up
for n in edge core; do ip netns exec $n sysctl -q -w net.ipv4.ip_forward=1; ip netns exec $n ip link set lo up; done
ip netns exec target ip link set lo up
ip netns exec edge ip route add 10.0.3.0/30 via 10.0.2.2
ip netns exec core ip route add 10.0.1.0/30 via 10.0.2.1
ip route del 10.0.2.0/30 2>/dev/null || true; ip route del 10.0.3.0/30 2>/dev/null || true
ip route add 10.0.2.0/30 via 10.0.1.2
ip route add 10.0.3.0/30 via 10.0.1.2
ip netns exec target ip route add default via 10.0.3.1
mkdir -p /tmp/t8web; echo 'SentryCare internal portal' > /tmp/t8web/index.html
ip netns exec target python3 -m http.server 80 -d /tmp/t8web >/tmp/t8web.log 2>&1 &
ip netns exec target python3 -m pyftpdlib -p 21 -d /tmp >/tmp/t8ftp.log 2>&1 &
sleep 1
