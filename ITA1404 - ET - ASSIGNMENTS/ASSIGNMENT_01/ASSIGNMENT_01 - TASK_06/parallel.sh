#!/bin/bash
# All three scanners at once. Usage: ./parallel.sh <templates-dir> <output-dir>
P=$1; O=$2; T=192.168.56.10; mkdir -p $O
timed(){ n=$1; shift; s=$(date +%s); "$@" >$O/$n.log 2>&1; echo "$n exit=$? seconds=$(($(date +%s)-s))" >> $O/times.txt; }
: > $O/times.txt
timed nuclei timeout 250 nuclei -t $P/http/exposures -u http://$T:8081 -duc -ni -nc -nmhe -retries 1 -o $O/nuclei.txt &
timed nikto timeout 250 nikto -h http://$T:8081 -nointeractive &
timed nmap timeout 250 nmap -n -sV --script vuln --script-timeout 45 -p 21,53,80,2121,8080,8081 $T &
wait
