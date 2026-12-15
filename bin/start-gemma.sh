#!/data/data/com.termux/files/usr/bin/bash
# Menyalakan Gemma 4 E4B (teks, gambar, audio) di port 8081.
# Memakai llama-server upstream, bukan binary patch smolmaxxing,
# karena projector Gemma 4 butuh build terbaru.
set -u
BASE="$HOME/agent-lokal"
BIN="$BASE/bin/llama-server"
MODEL="$BASE/models/gemma-4-E4B-it-Q4_K_M.gguf"
MMPROJ="$BASE/models/mmproj-F16.gguf"
LOG="$BASE/logs/gemma.log"
mkdir -p "$BASE/logs"

[ -x "$BIN" ] || { echo "Binary belum ada: $BIN"; exit 1; }
[ -f "$MODEL" ] || { echo "Model belum ada: $MODEL"; exit 1; }
[ -f "$MMPROJ" ] || { echo "mmproj belum ada: $MMPROJ"; exit 1; }

pkill -f 'llama-server' 2>/dev/null; sleep 1
termux-wake-lock 2>/dev/null || true

# CTX=8192 terbukti jalan di iQOO 11: task halo.txt selesai dengan tool
# write lalu read, konteks terpakai 19,2 persen. Override bila perlu.
CTX="${CTX:-8192}"
THREADS="${THREADS:-4}"

echo "Menyalakan Gemma: ctx=$CTX threads=$THREADS"
echo "Log: $LOG"

nohup "$BIN" \
  -m "$MODEL" \
  --mmproj "$MMPROJ" \
  --alias gemma-4-e4b \
  --jinja \
  -c "$CTX" -np 1 -t "$THREADS" \
  --temp 1.0 --top-p 0.95 --top-k 64 \
  --host 127.0.0.1 --port 8081 \
  > "$LOG" 2>&1 &

echo "PID $!"
echo "Tunggu sampai siap, cek: curl -s http://127.0.0.1:8081/health"
