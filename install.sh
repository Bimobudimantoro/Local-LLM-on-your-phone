#!/data/data/com.termux/files/usr/bin/bash
# Installer paket agent full lokal untuk iQOO 11 (Termux).
# Jalankan dari dalam folder paket hasil ekstrak:  bash install.sh
# Aman dijalankan ulang: unduhan model melanjutkan yang terputus.
set -u
SRC="$(cd "$(dirname "$0")" && pwd)"
BASE="$HOME/agent-lokal"
WORK="$HOME/agent-work"

echo "=== 1. Cek storage ==="
AVAIL_KB=$(df -k "$HOME" | tail -1 | awk '{print $4}')
AVAIL_GB=$((AVAIL_KB / 1024 / 1024))
echo "Storage kosong: ${AVAIL_GB} GB"
if [ "$AVAIL_GB" -lt 25 ]; then
  echo "PERINGATAN: paket full butuh kosong 25 GB. Punya kamu ${AVAIL_GB} GB."
  echo "Lanjut hanya kalau kamu yakin. Ctrl+C untuk berhenti."
  sleep 5
fi

echo "=== 2. Paket Termux ==="
pkg update -y
pkg install -y nodejs git python ripgrep fd jq curl tmux termux-api openssh

echo "=== 3. Agent Pi ==="
if command -v pi >/dev/null 2>&1; then
  echo "Pi sudah ada: $(pi --version 2>/dev/null), tidak diinstall ulang."
else
  npm install -g --ignore-scripts @earendil-works/pi-coding-agent
fi
pi --version || { echo "Pi gagal terpasang, berhenti."; exit 1; }

echo "=== 4. Salin paket ke $BASE ==="
mkdir -p "$BASE/bin" "$BASE/models" "$BASE/logs" "$BASE/cache" "$WORK"
cp -r "$SRC/bin/"* "$BASE/bin/"
cp -r "$SRC/daemon" "$BASE/"
cp "$SRC/.env.example" "$BASE/"
chmod +x "$BASE/bin/"*.sh "$BASE/bin/llama-server-smol" "$BASE/bin/llama-server" "$BASE/bin/llama-bench-smol" 2>/dev/null
"$BASE/bin/llama-server-smol" --help >/dev/null 2>&1 && echo "Binary Qwen jalan di HP ini." || echo "PERINGATAN: binary Qwen belum tentu jalan, cek manual: $BASE/bin/llama-server-smol --help"
mkdir -p "$HOME/.pi/agent"
# Tambah model lokal ke Pi tanpa menghapus provider lain yang sudah ada
python3 "$SRC/config/merge-models.py" || { echo "Gagal menambah model ke Pi, berhenti."; exit 1; }
# AGENTS.md hanya dipasang kalau belum ada, biar aturan lama tidak tertimpa
if [ -f "$HOME/.pi/agent/AGENTS.md" ]; then
  cp "$SRC/config/AGENTS.md" "$HOME/.pi/agent/AGENTS-lokal.md"
  echo "AGENTS.md lama dipertahankan, kontrak lokal disimpan sebagai AGENTS-lokal.md"
else
  cp "$SRC/config/AGENTS.md" "$HOME/.pi/agent/AGENTS.md"
fi
echo "Config Pi terpasang di ~/.pi/agent/"

echo "=== 5. Folder kerja ==="
cd "$WORK"
[ -d .git ] || { git init -q; git config user.email "agent@lokal"; git config user.name "Agent Lokal"; echo "# Folder kerja agent" > README.md; git add -A; git commit -qm "awal folder kerja agent"; }

unduh() {
  # unduh <url> <file> <nama>
  if [ -f "$2" ]; then echo "$3 sudah ada, cek ukuran: $(du -h "$2" | cut -f1)"; fi
  echo "Mengunduh $3 (bisa dilanjutkan kalau putus)..."
  curl -L -C - --retry 5 --retry-delay 5 -o "$2" "$1" || { echo "Unduh $3 gagal. Jalankan lagi install.sh untuk melanjutkan."; exit 1; }
}

echo "=== 6. Model Qwen 12,3 GB (otak utama) ==="
unduh "https://huggingface.co/hyperionaidev/Qwen3.6-35B-A3B-phone-GGUF/resolve/main/q36-q2-full.gguf" \
      "$BASE/models/q36-q2-full.gguf" "Qwen3.6-35B-A3B"
echo "Verifikasi SHA-256 Qwen..."
echo "723c881f8cbb11080fa4e500f4de53ab32d04aaebc8f497f629ff3ae425e5cd8  $BASE/models/q36-q2-full.gguf" | sha256sum -c - \
  || { echo "SHA-256 Qwen TIDAK COCOK. File rusak, hapus lalu unduh ulang."; exit 1; }

echo "=== 7. Model Gemma 4 E4B 5,0 GB + mmproj 1,0 GB (audio dan gambar) ==="
unduh "https://huggingface.co/unsloth/gemma-4-E4B-it-GGUF/resolve/main/gemma-4-E4B-it-Q4_K_M.gguf" \
      "$BASE/models/gemma-4-E4B-it-Q4_K_M.gguf" "Gemma 4 E4B"
unduh "https://huggingface.co/unsloth/gemma-4-E4B-it-GGUF/resolve/main/mmproj-F16.gguf" \
      "$BASE/models/mmproj-F16.gguf" "mmproj Gemma"

echo
echo "=== SELESAI ==="
echo "Langkah berikutnya:"
echo "1. Buat bot Telegram BARU di @BotFather, khusus agent ini. Jangan pakai bot reel."
echo "2. cp $BASE/.env.example $BASE/.env lalu isi token dan OWNER_ID kamu."
echo "3. Nyalakan otak:  $BASE/bin/start-qwen.sh"
echo "4. Cek siap:       $BASE/bin/status.sh"
echo "5. Tes agent:      cd $WORK && pi --print --provider lokal-qwen --model qwen3.6-35b-a3b 'Buat file halo.txt berisi kata halo, lalu tunjukkan isinya.'"
echo "6. Daemon Telegram: tmux new -s agent-lokal 'cd $BASE && node daemon/telegram-agent.js'"
