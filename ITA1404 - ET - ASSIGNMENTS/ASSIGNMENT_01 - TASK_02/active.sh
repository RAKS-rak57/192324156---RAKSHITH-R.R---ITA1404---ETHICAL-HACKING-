#!/bin/bash
# Active: direct probes against the lab replica only
run(){ echo "\$ $*"; "$@" 2>&1; echo; }
run ping -c 2 127.0.0.1
run dig @127.0.0.1 -p 5353 sentrycare.lab AXFR +nostats +nocmd
echo '$ nc 127.0.0.1 2121   (banner request)'; echo QUIT | nc -w 3 127.0.0.1 2121; echo
run nmap -sV -p 2121,5353,8080 127.0.0.1
