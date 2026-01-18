#!/bin/bash

LOG="eco365_quickscan.txt"
THREAT=0

echo "eco365 QuickScan Report" > "$LOG"
echo "Generated: $(date)" >> "$LOG"
echo "----------------------------------------" >> "$LOG"

echo "[eco365] Checking running processes..."
echo "=== TOP PROCESSES ===" >> "$LOG"
ps aux --sort=-%cpu | head -n 20 >> "$LOG"
echo >> "$LOG"

echo "[eco365] Checking for suspicious process names..."
SUSP=("crypt" "miner" "xmrig" "rat" "bot" "stealer" "payload" "shell")

for name in "${SUSP[@]}"; do
    MATCH=$(ps aux | grep -i "$name" | grep -v grep)
    if [ -n "$MATCH" ]; then
        echo "FLAGGED: $name" >> "$LOG"
        echo "$MATCH" >> "$LOG"
        THREAT=$((THREAT + 5))
    fi
done

echo >> "$LOG"

echo "[eco365] Checking open ports..."
echo "=== OPEN PORTS ===" >> "$LOG"
ss -tulpn >> "$LOG" 2>/dev/null
echo >> "$LOG"

echo "[eco365] Checking high ports (40000–49999)..."
HIGH=$(ss -tulpn | grep -E ':[4][0-9]{4}' || true)

if [ -n "$HIGH" ]; then
    echo "FLAGGED HIGH PORTS:" >> "$LOG"
    echo "$HIGH" >> "$LOG"
    THREAT=$((THREAT + 3))
else
    echo "No high ports detected." >> "$LOG"
fi

echo >> "$LOG"

echo "Threat Score: $THREAT" >> "$LOG"
echo "[eco365] QuickScan complete."
echo "Threat Score: $THREAT"
