#!/bin/bash
# Usage: ./run_nuclei.sh <templates-dir> <output-dir>
P=$1; O=$2
mkdir -p ~/.config/nuclei; touch ~/.config/nuclei/.nuclei-ignore
nuclei -t $P/http/exposures,$P/http/technologies,$P/http/exposed-panels,$P/http/misconfiguration,$P/network,$P/dns -l targets.txt -duc -ni -nc -nmhe -timeout 3 -retries 1 -rl 500 -c 25 -o $O/nuclei.txt -je $O/nuclei.json
