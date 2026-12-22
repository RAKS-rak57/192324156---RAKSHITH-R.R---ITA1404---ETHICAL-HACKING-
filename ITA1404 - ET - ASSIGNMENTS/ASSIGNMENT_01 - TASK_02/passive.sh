#!/bin/bash
# Passive: reads public-source copies only, sends no packets
cd "$(dirname "$0")"
for f in public/whois_record.txt public/search_results.txt; do echo "\$ cat $f"; cat $f; echo; done
