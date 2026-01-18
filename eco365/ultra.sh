#!/bin/bash

REPORT="eco365_report.txt"
SUMMARY="eco365_summary.txt"
THREAT=0

# ============================
# HEADER
# ============================
echo "eco365 ULTRA System Report" > "$REPORT"
echo "Generated: $(date)" >> "$REPORT"
echo "----------------------------------------" >> "$REPORT"
echo >> "$REPORT"

echo "eco365 ULTRA Summary" > "$SUMMARY"
echo "Generated: $(date)" >> "$SUMMARY"
echo "----------------------------------------" >> "$SUMMARY"
echo >> "$SUMMARY"

echo "[eco365] Starting full scan..."
echo

# ============================
# SYSTEM INFORMATION
# ============================
echo "[eco365] Collecting system information..."
echo "=== SYSTEM INFORMATION ===" >> "$REPORT"
uname -a >> "$REPORT"
echo >> "$REPORT"

echo "=== CPU INFORMATION ===" >> "$REPORT"
lscpu >> "$REPORT" 2>/dev/null
echo >> "$REPORT"

echo "=== MEMORY INFORMATION ===" >> "$REPORT"
free -h >> "$REPORT"
echo >> "$REPORT"

echo "=== DISK INFORMATION ===" >> "$REPORT"
df -h >> "$REPORT"
echo >> "$REPORT"

# ============================
# NETWORK INFORMATION
# ============================
echo "[eco365] Collecting network information..."
echo "=== NETWORK INTERFACES ===" >> "$REPORT"
ip a >> "$REPORT" 2>/dev/null
echo >> "$REPORT"

echo "=== ROUTING TABLE ===" >> "$REPORT"
ip route >> "$REPORT" 2>/dev/null
echo >> "$REPORT"

echo "=== DNS TEST ===" >> "$REPORT"
nslookup google.com >> "$REPORT" 2>/dev/null
echo >> "$REPORT"

echo "=== ACTIVE CONNECTIONS ===" >> "$REPORT"
ss -tulpn >> "$REPORT" 2>/dev/null
echo >> "$REPORT"

# ============================
# STARTUP / AUTOSTART
# ============================
echo "[eco365] Checking startup entries..."
echo "=== ENABLED SYSTEMD SERVICES ===" >> "$REPORT"
systemctl list-unit-files --type=service --state=enabled >> "$REPORT" 2>/dev/null
echo >> "$REPORT"

echo "=== USER CRONTAB ===" >> "$REPORT"
crontab -l >> "$REPORT" 2>/dev/null
echo >> "$REPORT"

echo "=== SYSTEM CRONTAB (/etc/crontab) ===" >> "$REPORT"
if [ -f /etc/crontab ]; then
    cat /etc/crontab >> "$REPORT"
else
    echo "No /etc/crontab found." >> "$REPORT"
fi
echo >> "$REPORT"

# ============================
# VIRTUAL ANTIVIRUS SCAN
# ============================
echo "[eco365] Running virtual antivirus scan..."
echo "=== VIRTUAL ANTIVIRUS SCAN ===" >> "$REPORT"

# Suspicious process names
SUSP=("crypt" "miner" "xmrig" "rat" "bot" "stealer" "payload" "shell")

echo "=== SUSPICIOUS PROCESS NAMES ===" >> "$REPORT"
for name in "${SUSP[@]}"; do
    MATCH=$(ps aux | grep -i "$name" | grep -v grep)
    if [ -n "$MATCH" ]; then
        echo "FLAGGED: $name" >> "$REPORT"
        echo "$MATCH" >> "$REPORT"
        THREAT=$((THREAT + 5))
    fi
done
echo >> "$REPORT"

# High ports
echo "=== HIGH PORTS (40000–49999) ===" >> "$REPORT"
HIGH=$(ss -tulpn | grep -E ':[4][0-9]{4}' || true)
if [ -n "$HIGH" ]; then
    echo "$HIGH" >> "$REPORT"
    THREAT=$((THREAT + 3))
else
    echo "None detected." >> "$REPORT"
fi
echo >> "$REPORT"

# Executables in /tmp or /dev/shm
echo "=== EXECUTABLES IN /tmp OR /dev/shm ===" >> "$REPORT"
TMP_EXEC=$(find /tmp /dev/shm -maxdepth 3 -type f -perm -111 2>/dev/null)
if [ -n "$TMP_EXEC" ]; then
    echo "$TMP_EXEC" >> "$REPORT"
    THREAT=$((THREAT + 8))
else
    echo "None detected." >> "$REPORT"
fi
echo >> "$REPORT"

# Logs
echo "=== AUTH LOG (last 50 lines) ===" >> "$REPORT"
if [ -f /var/log/auth.log ]; then
    tail -n 50 /var/log/auth.log >> "$REPORT"
elif [ -f /var/log/secure ]; then
    tail -n 50 /var/log/secure >> "$REPORT"
else
    echo "No auth log found." >> "$REPORT"
fi
echo >> "$REPORT"

echo "=== SYSLOG (last 50 lines) ===" >> "$REPORT"
if [ -f /var/log/syslog ]; then
    tail -n 50 /var/log/syslog >> "$REPORT"
elif [ -f /var/log/messages ]; then
    tail -n 50 /var/log/messages >> "$REPORT"
else
    echo "No syslog found." >> "$REPORT"
fi
echo >> "$REPORT"

# ============================
# THREAT SCORE
# ============================
LEVEL="LOW"
if [ "$THREAT" -ge 10 ]; then LEVEL="MEDIUM"; fi
if [ "$THREAT" -ge 20 ]; then LEVEL="HIGH"; fi

echo "=== eco365 THREAT SCORE ===" >> "$REPORT"
echo "Threat Score: $THREAT" >> "$REPORT"
echo "Threat Level: $LEVEL" >> "$REPORT"
echo >> "$REPORT"

# ============================
# SUMMARY FILE
# ============================
echo "Threat Score: $THREAT" >> "$SUMMARY"
echo "Threat Level: $LEVEL" >> "$SUMMARY"
echo >> "$SUMMARY"

echo "=== MEMORY SUMMARY ===" >> "$SUMMARY"
free -h >> "$SUMMARY"
echo >> "$SUMMARY"

echo "=== DISK SUMMARY ===" >> "$SUMMARY"
df -h >> "$SUMMARY"
echo >> "$SUMMARY"

echo "=== NETWORK SUMMARY ===" >> "$SUMMARY"
ip -4 a | grep inet >> "$SUMMARY"
echo >> "$SUMMARY"

echo "[eco365] Scan complete."
echo "Report saved to: $REPORT"
echo "Summary saved to: $SUMMARY"
echo
