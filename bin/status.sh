#!/data/data/com.termux/files/usr/bin/bash
# Cek model mana yang hidup dan siap.
for port in 8090 8081; do
  printf "port %s: " "$port"
  curl -s -m 3 "http://127.0.0.1:$port/health" || printf "mati"
  echo
done
echo
df -h "$HOME" | tail -1
free -m 2>/dev/null | head -2 || true
