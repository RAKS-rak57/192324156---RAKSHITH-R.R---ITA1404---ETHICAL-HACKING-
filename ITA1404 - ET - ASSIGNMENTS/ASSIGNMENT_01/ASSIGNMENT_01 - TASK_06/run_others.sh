#!/bin/bash
# Nikto (web) and Nmap vulnerability scripts. Usage: ./run_others.sh <output-dir>
O=$1
nikto -h http://192.168.56.10:8081 -maxtime 90 -nointeractive -Format htm -output $O/nikto.htm > $O/nikto.txt 2>&1
