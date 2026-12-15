#!/data/data/com.termux/files/usr/bin/bash
# Menyalakan otak utama Qwen3.6-35B-A3B (smolmaxxing) di port 8090.
# Satu model saja yang hidup dalam satu waktu, biar RAM tidak rebutan.
set -u
BASE="$HOME/agent-lokal"
BIN="$BASE/bin/llama-server-smol"
MODEL="$BASE/models/q36-q2-full.gguf"
LOG="$BASE/logs/qwen.log"
mkdir -p "$BASE/logs" "$BASE/cache/q36f"

[ -x "$BIN" ] || { echo "Binary belum ada: $BIN"; exit 1; }
[ -f "$MODEL" ] || { echo "Model belum ada: $MODEL"; exit 1; }

# Matikan model lain dulu
pkill -f 'llama-server' 2>/dev/null; sleep 1

termux-wake-lock 2>/dev/null || true

# Default hasil tuning terukur di iQOO 11 Bimo, 15 Dec 2026.
# Tes 100 token yang sama: baseline POOL=60 CTX=4096 THREADS=4 BIAS=0.005
# decode 6,05 tok/s. Setting final di bawah decode 9,45 tok/s, total 13,8
# detik, RAM tersedia sekitar 7,1 GB. Threads 5 gugur total (0,33-0,50
# tok/s), pool 40 dan 80 sama-sama sekitar 4,4 tok/s, pool 100 dibunuh
# Android saat load. Kualitas jawaban pada BIAS=0.02 sedang dites lewat task
# Pi, belum diklaim lulus. Kalau kualitas terasa turun, pakai BIAS=0.01
# (8,51 tok/s) atau BIAS=0.005 (7,57 tok/s pada ctx yang sama).
# Semua bisa dioverride, contoh: BIAS=0.01 ./start-qwen.sh
POOL="${POOL:-60}"
CTX="${CTX:-32768}"
THREADS="${THREADS:-4}"
BIAS="${BIAS:-0.02}"

echo "Menyalakan Qwen: pool=$POOL ctx=$CTX threads=$THREADS bias=$BIAS"
echo "Log: $LOG"

GGML_MOE_PAGER=1 \
GGML_REPACK_CACHE="$BASE/cache/q36f" \
GGML_MOE_POOL="$POOL" \
GGML_MOE_BIAS="$BIAS" \
GGML_MOE_PREFETCH_K=8 \
GGML_MOE_PREFETCH_AHEAD=2 \
GGML_MOE_READERS=8 \
nohup "$BIN" \
  -m "$MODEL" \
  --alias qwen3.6-35b-a3b \
  -c "$CTX" -np 1 \
  --host 127.0.0.1 --port 8090 \
  --reasoning off -cram 0 -fa on \
  -ctk q8_0 -ctv q8_0 \
  -ub 4 -b 64 \
  -t "$THREADS" \
  --jinja \
  > "$LOG" 2>&1 &

echo "PID $!"
echo "Tunggu sampai siap, cek: curl -s http://127.0.0.1:8090/health"
