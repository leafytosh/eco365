#!/bin/bash

LOG="eco365_report.txt"

echo "eco365 System Report" > "$LOG"
echo "Generated: $(date)" >> "$LOG"
echo "----------------------------------------" >> "$LOG"

echo "=== SYSTEM INFORMATION ===" >> "$LOG"
uname -a >> "$LOG"
echo >> "$LOG"

echo "=== CPU INFORMATION ===" >> "$LOG"
lscpu >> "$LOG"
echo >> "$LOG"

echo "=== MEMORY INFORMATION ===" >> "$LOG"
free -h >> "$LOG"
echo >> "$LOG"

echo "=== DISK INFORMATION ===" >> "$LOG"
df -h >> "$LOG"
echo >> "$LOG"

echo "=== NETWORK INTERFACES ===" >> "$LOG"
ip a >> "$LOG"
echo >> "$LOG"

echo "=== ROUTING TABLE ===" >> "$LOG"
ip route >> "$LOG"
echo >> "$LOG"

echo "=== DNS TEST ===" >> "$LOG"
nslookup google.com >> "$LOG" 2>/dev/null
echo >> "$LOG"

echo "eco365 sysinfo complete."
