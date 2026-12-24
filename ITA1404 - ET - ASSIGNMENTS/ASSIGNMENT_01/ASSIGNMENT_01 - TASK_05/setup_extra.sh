#!/bin/bash
# Run after setup_lab.sh: adds the custom web app (8081) and a fake-banner FTP (2121)
cd "$(dirname "$0")"; mkdir -p /tmp/app/backup
cat > /tmp/app/records.php <<'P'
<?php  // intentionally vulnerable: no login check (lab only)
$r=[101=>'Dummy Patient A',102=>'Dummy Patient B'];
echo htmlspecialchars($r[(int)($_GET['id']??0)]??'Not found');
P
echo '<title>SentryCare Records</title>' > /tmp/app/index.html
echo 'DB_PASSWORD=dummy-lab-value' > /tmp/app/.env
ip netns exec target php -S 192.168.56.10:8081 -t /tmp/app >/tmp/php.log 2>&1 </dev/null &
ip netns exec target python3 fake_ftp.py >/dev/null 2>&1 </dev/null &
sleep 2
