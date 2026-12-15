#!/data/data/com.termux/files/usr/bin/bash
# Untuk Termux:Boot. Salin ke ~/.termux/boot/start-agent.sh lalu chmod +x.
# Menyalakan daemon Telegram dan model Qwen setelah HP restart.
termux-wake-lock
sleep 10
tmux new-session -d -s agent-lokal \
  "cd $HOME/agent-lokal && node daemon/telegram-agent.js >> logs/daemon.log 2>&1"
$HOME/agent-lokal/bin/start-qwen.sh
