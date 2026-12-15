#!/data/data/com.termux/files/usr/bin/bash
# Tuning Qwen satu variabel per ronde, hasil tercatat otomatis.
# Contoh ronde berurutan (pool,ctx,threads,bias):
#   tuning-qwen.sh 60,4096,6,0.005 60,8192,4,0.005
# Ukur server yang sedang jalan saja, tanpa restart:
#   tuning-qwen.sh --ukur-saja
# Catatan kecil saja yang ditulis: ~/agent-lokal/tuning.log
set -u
BASE="${AGENT_LOKAL:-$HOME/agent-lokal}"
PORT="${PORT:-8090}"
LOG="$BASE/tuning.log"
mkdir -p "$BASE"

ukur() {
  local mulai selesai
  mulai=$(date +%s)
  curl -s -m 900 "http://127.0.0.1:$PORT/v1/chat/completions" \
    -H 'Content-Type: application/json' \
    -d '{"model":"qwen3.6-35b-a3b","messages":[{"role":"user","content":"Hitung dari 1 sampai 100, satu angka per baris."}],"max_tokens":100,"temperature":0}' \
    > /dev/null
  local rc=$?
  selesai=$(date +%s)
  echo "tes 100 token: $((selesai - mulai)) detik, curl exit $rc"
}

catat() { echo "$*" | tee -a "$LOG"; }

if [ "${1:-}" = "--ukur-saja" ]; then
  catat "== $(date '+%F %T') ukur saja, tanpa restart =="
  ukur | tee -a "$LOG"
  tail -8 "$BASE/logs/qwen.log" 2>/dev/null | tee -a "$LOG"
  free -m 2>/dev/null | tee -a "$LOG"
  exit 0
fi

if [ $# -eq 0 ]; then
  echo "Pakai: tuning-qwen.sh POOL,CTX,THREADS,BIAS [ronde berikutnya...]"
  echo "Contoh: tuning-qwen.sh 60,4096,6,0.005 60,8192,4,0.005"
  echo "Atau:   tuning-qwen.sh --ukur-saja"
  exit 1
fi

for ronde in "$@"; do
  IFS=, read -r pool ctx threads bias <<EOF
$ronde
EOF
  bias="${bias:-0.005}"
  catat "== $(date '+%F %T') pool=$pool ctx=$ctx threads=$threads bias=$bias =="
  POOL="$pool" CTX="$ctx" THREADS="$threads" BIAS="$bias" "$BASE/bin/start-qwen.sh"
  siap=0
  for i in $(seq 1 120); do
    if curl -s -m 2 "http://127.0.0.1:$PORT/health" | grep -q '"status":"ok"'; then
      siap=1; catat "siap sesudah kira kira $((i * 3)) detik pengecekan"; break
    fi
    sleep 3
  done
  if [ "$siap" -ne 1 ]; then
    catat "GAGAL: tidak siap dalam 6 menit, ronde dilewati"
    tail -8 "$BASE/logs/qwen.log" 2>/dev/null | tee -a "$LOG"
    continue
  fi
  ukur | tee -a "$LOG"
  tail -8 "$BASE/logs/qwen.log" 2>/dev/null | tee -a "$LOG"
  free -m 2>/dev/null | tee -a "$LOG"
done
echo "Selesai. Catatan lengkap: $LOG"
