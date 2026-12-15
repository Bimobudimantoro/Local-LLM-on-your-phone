#!/data/data/com.termux/files/usr/bin/bash
# Satu perintah: nyalakan Qwen bila belum hidup, tunggu siap, masuk Pi.
set -u
BASE="$HOME/agent-lokal"
WORK="$HOME/agent-work"

if curl -s -m 2 http://127.0.0.1:8090/health | grep -q '"status":"ok"'; then
  echo "Qwen sudah hidup, langsung masuk Pi."
else
  echo "Menyalakan Qwen lokal..."
  "$BASE/bin/start-qwen.sh"
  siap=0
  for i in $(seq 1 120); do
    if curl -s -m 2 http://127.0.0.1:8090/health | grep -q '"status":"ok"'; then
      siap=1
      echo "Qwen siap. Masuk Pi..."
      break
    fi
    echo "Menunggu Qwen... $i"
    sleep 3
  done
  if [ "$siap" -ne 1 ]; then
    echo "Qwen belum siap dalam 6 menit. Cek log:"
    tail -20 "$BASE/logs/qwen.log"
    exit 1
  fi
fi

python3 -c "import json,pathlib; p=pathlib.Path.home()/'.pi/agent/models.json'; d=json.loads(p.read_text()); m=d['providers']['lokal-qwen']['models'][0]; m['contextWindow']=32768; m['maxTokens']=2048; p.write_text(json.dumps(d,indent=2))"
cd "$WORK" || exit 1
exec pi --no-skills --no-extensions --no-prompt-templates \
  --provider lokal-qwen --model qwen3.6-35b-a3b
