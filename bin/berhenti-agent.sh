#!/data/data/com.termux/files/usr/bin/bash
# Berhenti total: matikan model lokal dan lepas wake lock.
set -u
BASE="$HOME/agent-lokal"
"$BASE/bin/stop-model.sh"
sleep 1
if curl -s -m 2 http://127.0.0.1:8090/health >/dev/null 2>&1; then
  echo "Qwen masih menjawab di port 8090. Cek proses llama-server."
else
  echo "Agent lokal berhenti. Qwen mati, RAM bebas."
fi
