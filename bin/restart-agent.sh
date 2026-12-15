#!/data/data/com.termux/files/usr/bin/bash
# Restart bersih: matikan model, lalu nyalakan Qwen dan masuk Pi.
set -u
BASE="$HOME/agent-lokal"
"$BASE/bin/berhenti-agent.sh"
sleep 2
exec "$BASE/bin/mulai-agent.sh"
