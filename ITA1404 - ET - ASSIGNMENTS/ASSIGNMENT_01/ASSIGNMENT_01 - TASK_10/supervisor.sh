#!/bin/bash
cd "$(dirname "$0")"; O=../outputs; : > $O/pump_crashes.log
for p in $(seq 15001 15010); do
  ( while true; do python3 pump.py $p >/tmp/pump_$p.log 2>&1; echo "$(date +%T) pump $p exited (simulated crash), restarting" >> $O/pump_crashes.log; sleep 0.2; done ) &
done
sleep 1
