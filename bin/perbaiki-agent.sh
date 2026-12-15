#!/data/data/com.termux/files/usr/bin/bash
set -eu
python3 - <<'PY'
import json,pathlib
p=pathlib.Path.home()/'.pi/agent/models.json'
d=json.loads(p.read_text())
d['providers']['lokal-qwen']['models'][0]['contextWindow']=32768
d['providers']['lokal-qwen']['models'][0]['maxTokens']=2048
p.write_text(json.dumps(d,indent=2))
print('contextWindow Qwen = 32768, maxTokens = 2048')
rule='''
## Batas keras konteks lokal
- Jangan pernah read file utuh bila file lebih dari 80 baris. Pakai grep, head, atau tail maksimal 80 baris.
- Satu putaran maksimal membaca 2 file. Ringkas temuan sebelum lanjut.
- Output perintah dibatasi head/tail/grep, jangan tumpahkan log panjang.
- Bila konteks melewati 60 persen, berhenti membaca, laporkan progres dan bukti, minta sesi baru.
- Jawaban akhir maksimal 1200 kata. Utamakan bukti, bukan penjelasan panjang.
'''
for name in ['.pi/agent/AGENTS.md','AGENTS.md']:
    f=pathlib.Path.home()/name
    if f.exists():
        s=f.read_text()
        if 'Batas keras konteks lokal' not in s:
            f.write_text(s.rstrip()+'\n'+rule)
            print('aturan konteks ditambah ke',f)
PY
cd ~/agent-lokal/bin
curl -fsSL -O https://raw.githubusercontent.com/Bimobudimantoro/Local-LLM-on-your-phone/main/bin/mulai-agent.sh
chmod +x mulai-agent.sh
echo 'Perbaikan selesai. Jalankan mulai-agent.sh untuk sesi baru.'
