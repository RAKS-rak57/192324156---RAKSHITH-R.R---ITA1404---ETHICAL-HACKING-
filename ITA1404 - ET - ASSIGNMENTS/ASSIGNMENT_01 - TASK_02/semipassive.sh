#!/bin/bash
# Semi-passive: one normal page load plus offline certificate and breach lookups
cd "$(dirname "$0")"
run(){ echo "\$ $*"; "$@" 2>&1; echo; }
run curl -si http://127.0.0.1:8080/
run openssl x509 -in cert.pem -noout -ext subjectAltName
run grep sentrycare public/breach_list.csv
