<p align="center">
  <img src="assets/banner.svg" alt="Local LLM on Your Phone" width="100%">
</p>

<h1 align="center">📱🤖 Local LLM on Your Phone</h1>

<p align="center">
  <strong>A full local agent on an iQOO 11</strong> · Qwen3.6-35B-A3B · Gemma 4 E4B · Pi · Termux
</p>

<p align="center">
  Give it a task. It starts working with tools, tests the result, and reports back with evidence. No cloud API. No tutorial-style replies.
</p>

<p align="center">
  <a href="#final-settings"><img alt="Qwen decode 9.45 tok/s" src="https://img.shields.io/badge/Qwen_decode-9.45_tok%2Fs-16a34a"></a>
  <a href="#tuning-results"><img alt="Qwen context 32768" src="https://img.shields.io/badge/Qwen_context-32768-0284c7"></a>
  <a href="#how-to-use"><img alt="Pi agent" src="https://img.shields.io/badge/agent-Pi-4f46e5"></a>
  <a href="#honest-limits"><img alt="Fully local" src="https://img.shields.io/badge/cloud_API-not_used-111827"></a>
</p>

<p align="center">
  <a href="#test-device-disclaimer">Disclaimer</a> ·
  <a href="#proof-from-the-phone">Proof</a> ·
  <a href="#what-is-inside">Inside</a> ·
  <a href="#installation">Install</a> ·
  <a href="#how-to-use">Use</a> ·
  <a href="#final-settings">Settings</a> ·
  <a href="#tuning-results">Tuning</a> ·
  <a href="#troubleshooting">Troubleshooting</a>
</p>

<p align="center">
  🇮🇩 <a href="README-id.md">Baca versi Bahasa Indonesia</a>
</p>

> [!IMPORTANT]
> Every speed number here was measured directly on one iQOO 11 on 15 December 2026. The `BIAS=0.02` setting passed a real Pi task: the local model wrote `tuning-final.txt`, read it back, verified it with shell tools, and confirmed a size of 284 bytes. Screen-off behavior is still unproven.

## 🧪 Test device disclaimer

> [!CAUTION]
> This was tested on **one iQOO 11 unit**. Another phone may be faster, slower, fail to load the model, or have the process killed by Android. These numbers are a field report, not a promise for every device.

| Test device | Specification and conditions |
| --- | --- |
| Phone | iQOO 11 |
| Chipset | Snapdragon 8 Gen 2 |
| CPU | 1 prime Cortex-X3 core, 4 performance cores, 3 efficiency cores |
| RAM | 16 GB, reported as 15,262 MB by the system |
| Available RAM during tuning | About 7.0 to 7.3 GB |
| Storage | About 18 GB of models, 7.8 GB repack cache, about 26 GB total |
| Environment | Android 16, Termux, Pi v1.10.0, Termux battery set to Unrestricted |
| Main model | Qwen3.6-35B-A3B phone GGUF, about 12.3 GB, smolmaxxing expert pager |
| Second model | Gemma 4 E4B, about 5.0 GB, plus about 1.0 GB mmproj |
| Speed test | Count from 1 to 100, `max_tokens=100`, `temperature=0` |
| Fastest measured setting | `POOL=60 CTX=32768 THREADS=4 BIAS=0.02`, 9.45 tok/s decode |

Before trying it:

- ⚠️ A phone with less RAM may need a smaller `POOL`, a smaller `CTX`, or both.
- 🔥 Local inference heats the phone and drains the battery. Use a charger for long tasks.
- 🧠 `BIAS=0.02` was fastest and passed the Pi task test. If quality drops on another task, try `BIAS=0.01` or `0.005`.
- 🌙 Screen-off behavior is unproven. Android may restrict Termux in the background.
- 💾 Keep at least 30 GB free for models, cache, and working files.
- 🔐 The agent can use file and shell tools. Never place private keys, wallets, passwords, or unrelated tokens in its work folder.
- 📱 The result images below come from this test device. They are not an official manufacturer benchmark.

## 🖼️ Proof from the phone

<p align="center">
  <img src="assets/result-terminal.svg" alt="Terminal result showing Qwen at 9.45 tokens per second" width="100%">
</p>

<p align="center">
  <img src="assets/pi-result.svg" alt="Pi local agent completing tuning-final.txt with 284 byte evidence" width="100%">
</p>

<p align="center">
  <img src="assets/tuning-chart.svg" alt="Qwen tuning decode chart" width="100%">
</p>

<details>
<summary><strong>🧪 Proven and unproven</strong></summary>

- ✅ Gemma 4 E4B at context 8192 completed `halo.txt` with `write`, then `read`.
- ✅ Qwen completed `qwen.txt` with `write`, `read`, and `ls -la`, reporting 10 byte evidence.
- ✅ Qwen reached **9.45 tok/s** at pool 60, context 32768, threads 4, bias 0.02.
- ✅ At bias 0.02, Qwen completed `tuning-final.txt` and confirmed **284 bytes**.
- ⏳ Screen-off behavior and the Telegram daemon end-to-end flow are not claimed as proven.

</details>

<details>
<summary><strong>🧭 How it works</strong></summary>

```mermaid
flowchart LR
    A[👤 Your task] --> B[🥧 Pi in Termux]
    B --> C[🧠 Local Qwen :8090]
    B --> D[👁️ Local Gemma :8081]
    B --> E[🛠️ File and shell tools]
    E --> F[✅ Tested evidence]
    F --> A
```

</details>

## ✨ Summary

| Part | What it does |
| --- | --- |
| Agent | Pi in Termux with read, write, edit, bash, grep, find, and ls tools |
| Main brain | Qwen3.6-35B-A3B phone GGUF through a patched smolmaxxing llama-server on port `8090` |
| Second model | Gemma 4 E4B plus mmproj for text, image, and audio on port `8081` |
| Optional remote control | Dependency-free Telegram daemon that only accepts commands from `OWNER_ID` |
| Work contract | `config/AGENTS.md`, anti-template rules, evidence required |
| Real storage use | About 26 GB total, including about 18 GB of models and a 7.8 GB repack cache |

## 🧰 What is inside

- `install.sh`, one-command Termux installer.
- `bin/start-qwen.sh`, starts Qwen with the tuned defaults.
- `bin/start-gemma.sh`, starts Gemma with context 8192.
- `bin/status.sh` and `bin/stop-model.sh`, check and stop models.
- `bin/tuning-qwen.sh`, runs one-variable tuning rounds and records results.
- `config/merge-models.py`, adds local providers to Pi without deleting existing providers.
- `config/models.json`, `lokal-qwen` and `lokal-gemma` providers.
- `daemon/telegram-agent.js`, optional Telegram daemon.
- `TUNING-LOG.md`, tuning notes and measured numbers.
- `assets/*.svg`, README banner, terminal result, Pi result, and tuning chart.

Static aarch64 binaries are not stored in Git. They belong in the release zip so the repository stays light.

## 📥 Installation, step by step from zero

<a id="installation"></a>

New here? Follow these steps in order. You do not need a computer, everything happens on the phone.

### Step 0: Check your phone first

- Android phone, arm64. Tested on iQOO 11 (Snapdragon 8 Gen 2, 16 GB RAM). Other phones are untested and may be slower or fail to load.
- At least **30 GB free storage**. Real use is about 26 GB after the repack cache is created.
- **WiFi** for the model download, about 18 GB in total. Do not use mobile data.
- Battery above 50 percent or plugged in. The first load and cache build take a while.

### Step 1: Install Termux

Install **Termux** from F-Droid (the Play Store build is outdated). Open it once and let it finish its first setup.

### Step 2: Download the release zip

1. Open this repository in your phone browser.
2. Tap **Releases** on the right side, or scroll down on mobile.
3. Open the latest release and download **`agent-lokal-iqoo11.zip`** from Assets.
4. Do not use the green Code button. Cloning the repo alone has no binaries and will not install.

### Step 3: Extract the zip in Termux

Allow Termux to access storage, then extract:

```bash
termux-setup-storage
pkg install -y unzip
cd ~/storage/downloads
unzip agent-lokal-iqoo11.zip
cd paket
```

If the zip landed in a different folder, move it to Downloads first, or adjust the `cd` path.

### Step 4: Run the installer

```bash
bash install.sh
```

One command does everything. The installer:

1. Installs the Termux packages it needs.
2. Reuses Pi if it already exists, otherwise installs it.
3. Copies the package to `~/agent-lokal`.
4. Adds `lokal-qwen` and `lokal-gemma` to `~/.pi/agent/models.json` without deleting your other providers.
5. Creates the work folder `~/agent-work`.
6. Downloads Qwen (about 12.3 GB) and Gemma (about 6 GB) with resume support. If the download breaks, run `bash install.sh` again and it continues where it stopped.
7. Verifies the Qwen SHA-256 and stops if the file is corrupted.

Wait until it prints that installation is finished. Do not close Termux during the download.

### Step 5: Let Termux run in the background

In Android Settings, open Apps, Termux, Battery, and set it to **Unrestricted**. Without this, Android may kill the model while it loads.

### Step 6: Start the agent

```bash
~/agent-lokal/bin/mulai-agent.sh
```

This starts Qwen if needed, waits until the health check is ready (first load can take 2 to 3 minutes, longer while the cache builds), then opens Pi in slim mode.

Check anytime with:

```bash
~/agent-lokal/bin/status.sh
curl -s http://127.0.0.1:8090/health
```

Healthy means the health output shows `"status":"ok"`.

### Step 7: Give it a first task

Inside Pi, type a small task and watch it use tools:

```text
Create halo.txt containing the word halo, read it back, and report the file size as evidence.
```

If it creates the file, verifies it, and reports the size, your local agent works.

### Step 8: Stop and restart

```bash
~/agent-lokal/bin/berhenti-agent.sh
~/agent-lokal/bin/restart-agent.sh
```

Stop frees the RAM. Restart stops, then starts Qwen and Pi again. If Termux was killed or the phone rebooted, just run `mulai-agent.sh` again.

The Telegram daemon is optional. If you use it, create a new bot with @BotFather, copy `.env.example` to `.env`, and fill in the token and `OWNER_ID` yourself. Never share or screenshot `.env`.

Stuck? See Troubleshooting below before reinstalling. Most failures are storage, battery restrictions, or downloading over mobile data.

## 🚀 How to use

<a id="how-to-use"></a>

### Qwen in Pi

Local sessions must stay slim. Hundreds of skills and extensions can fill the context before the task even starts.

```bash
cd ~/agent-work && pi --no-skills --no-extensions --no-prompt-templates \
  --provider lokal-qwen --model qwen3.6-35b-a3b
```

Example task inside Pi:

```text
Create halo.txt containing the word halo, read it back, then report its contents and byte size as evidence.
```

### Gemma in Pi

```bash
~/agent-lokal/bin/start-gemma.sh
cd ~/agent-work && pi --no-skills --no-extensions --no-prompt-templates \
  --provider lokal-gemma --model gemma-4-e4b
```

Only one model runs at a time. The Qwen and Gemma start scripts stop the other model so RAM is not contested.


### ▶️ Start, stop, and restart

One command starts Qwen if needed, waits until health is ready, then opens Pi in slim mode:

```bash
~/agent-lokal/bin/mulai-agent.sh
```

Stop the local model and release the wake lock:

```bash
~/agent-lokal/bin/berhenti-agent.sh
```

Restart cleanly, then enter Pi:

```bash
~/agent-lokal/bin/restart-agent.sh
```

If Termux was closed, open Termux again and run `mulai-agent.sh`. The model loads again, usually about 2 to 3 minutes on the test iQOO 11.

If Pi still shows `/16k` or responses get truncated, run the repair script once, then start a fresh session:

```bash
~/agent-lokal/bin/perbaiki-agent.sh
~/agent-lokal/bin/mulai-agent.sh
```

`mulai-agent.sh` also forces Qwen `contextWindow=32768` and `maxTokens=2048` on every start. The agent rules forbid reading whole files over 80 lines, limit each round to 2 files, and stop reading at 60 percent context.


### Status and stop

```bash
~/agent-lokal/bin/status.sh
~/agent-lokal/bin/stop-model.sh
```

<details>
<summary><strong>✈️ Optional Telegram daemon</strong></summary>

After `.env` is filled and a model is running:

```bash
tmux new -s agent-lokal 'cd ~/agent-lokal && node daemon/telegram-agent.js'
```

Examples:

- `Create a Python compound interest script, run it, and send the result.`
- `Audit the agent-work folder and report which files can be removed.`
- `/gemma Explain this image.` after starting Gemma.
- `/status` to check which model is alive.

The daemon only accepts `OWNER_ID`, queues one task at a time, and creates a git checkpoint in the work folder before a task when files have changed.

</details>

## 🏆 Final settings

<a id="final-settings"></a>

Qwen defaults:

```bash
POOL=60 CTX=32768 THREADS=4 BIAS=0.02 ~/agent-lokal/bin/start-qwen.sh
```

That is the same as running the script with no overrides:

```bash
~/agent-lokal/bin/start-qwen.sh
```

| Variable | Default | Measured reason |
| --- | ---: | --- |
| `POOL` | 60 | Pool 40 and 80 were both about 4.4 tok/s. Pool 100 was killed by Android during load |
| `CTX` | 32768 | Same short-test speed as 16384, with twice the working space |
| `THREADS` | 4 | Threads 5 collapsed to 0.33 to 0.50 tok/s |
| `BIAS` | 0.02 | 9.45 tok/s decode and the Pi task passed with 284 byte evidence |

Gemma defaults:

```bash
CTX=8192 THREADS=4 ~/agent-lokal/bin/start-gemma.sh
```

Pi config is aligned with the servers: Qwen `contextWindow` 32768, Gemma 8192.

> [!WARNING]
> A larger `BIAS` pushes expert routing toward experts already resident in RAM. Speed rises, but answer quality can change. If quality feels worse on your task, lower it to `BIAS=0.01` at a measured 8.51 tok/s, or `BIAS=0.005` at 7.57 tok/s with context 32768.

## 📊 Tuning results

<a id="tuning-results"></a>

Every Qwen number uses the same test on the same iQOO 11: count from 1 to 100, `max_tokens=100`, `temperature=0`.

| Setting | 100 token test | Decode | Result |
| --- | ---: | ---: | --- |
| `POOL=100 CTX=16384 THREADS=4` | died during load | - | Killed by Android |
| `POOL=60 CTX=4096 THREADS=4 BIAS=0.005` | 24.7 s | 6.05 tok/s | Official baseline, load 2 min 42 s |
| `POOL=40 CTX=4096 THREADS=4` | 28.5 s | 4.48 tok/s | Slower than pool 60 |
| `POOL=80 CTX=4096 THREADS=4` | 32.5 s | 4.43 tok/s | Slower than pool 60 |
| `POOL=60 CTX=4096 THREADS=5` | 6 min 28 s | 0.33 tok/s | Failed, fifth thread was the problem |
| `POOL=80 CTX=4096 THREADS=5` | 4 min 57 s | 0.50 tok/s | Failed |
| `POOL=60 CTX=8192 THREADS=4 BIAS=0.005` | 20.2 s | 6.67 tok/s | About 7.3 GB RAM available |
| `POOL=60 CTX=16384 THREADS=4 BIAS=0.005` | 17.6 s | 7.60 tok/s | About 7.1 GB RAM available |
| `POOL=60 CTX=32768 THREADS=4 BIAS=0.005` | 17.5 s | 7.57 tok/s | About 7.3 GB RAM available |
| `POOL=60 CTX=32768 THREADS=4 BIAS=0.01` | 16.0 s | 8.51 tok/s | About 41 percent above baseline |
| `POOL=60 CTX=32768 THREADS=4 BIAS=0.02` | 13.8 s | 9.45 tok/s | About 56 percent above baseline, Pi task passed |

What the data supports:

- Threads 4 wins. Threads 5 is not slightly slower, it collapses.
- Pool 60 is the sweet spot on this phone. Pool 40 and 80 are both about 4.4 tok/s.
- A larger context did not slow the short test while pool stayed at 60 and threads stayed at 4.
- Bias gave the largest speed gain, and the Pi task at bias 0.02 passed with 284 byte evidence.

<details>
<summary><strong>🔧 Run your own tuning</strong></summary>

Each round uses `POOL,CTX,THREADS,BIAS`. Change one variable per round so the cause stays clear.

```bash
~/agent-lokal/bin/tuning-qwen.sh 60,32768,4,0.01
```

Several rounds in sequence:

```bash
~/agent-lokal/bin/tuning-qwen.sh \
  60,32768,4,0.005 \
  60,32768,4,0.01 \
  60,32768,4,0.02
```

Results are recorded in `~/agent-lokal/tuning.log`. The script waits for health to truly return `ok`, because a loading server can still answer curl with HTTP 503.

</details>

<details>
<summary><strong>🛠️ Troubleshooting</strong></summary>

<a id="troubleshooting"></a>

### Server loads for a long time

Model loading can take about 2 to 3 minutes. Check health and logs:

```bash
curl -s http://127.0.0.1:8090/health
tail -20 ~/agent-lokal/logs/qwen.log
```

An HTTP `503` loading response means the server is alive but the model is not ready.

### Qwen dies or Termux restarts

Do not return to pool 100. Start from the tuned defaults. If it still dies, lower one variable at a time:

```bash
POOL=60 CTX=16384 THREADS=4 BIAS=0.01 ~/agent-lokal/bin/start-qwen.sh
POOL=60 CTX=8192 THREADS=4 BIAS=0.005 ~/agent-lokal/bin/start-qwen.sh
```

### Pi context is already full

Use slim mode:

```bash
pi --no-skills --no-extensions --no-prompt-templates \
  --provider lokal-qwen --model qwen3.6-35b-a3b
```

This does not delete skills or extensions. It only avoids loading them in that session.

### Speed collapses with the screen off

Keep Termux in the foreground, set battery to Unrestricted, and keep the wake lock active. Screen-off behavior on this setup is still unproven.

</details>

## ⚠️ Honest limits

<a id="honest-limits"></a>

- This is not a cloud model replacement for every task. Prompt processing and long agent loops are still slow compared with hosted APIs.
- Qwen vision through an external mmproj with the patched expert pager is unproven here. Image and audio are assigned to Gemma.
- Pi has no per-tool-call approval system. Safety comes from a dedicated work folder, tool limits, git checkpoints, the work contract, and your own discipline about secrets.
- Heat and throttling are real. Long tasks belong on a charger.
- The Telegram daemon is optional and its end-to-end flow is not claimed as proven in this report.

## 📦 Repository and zip note

This repository contains source, scripts, config, README files, and SVG assets. Static aarch64 binaries are not stored in Git, they belong in the release zip so the repository stays light. Never commit `.env`, bot tokens, passwords, or private keys.

## 🙏 Credits

Built around Pi, llama.cpp, the smolmaxxing expert-pager work, Qwen3.6-35B-A3B phone GGUF, and Gemma 4 E4B GGUF. Measured and tuned on an iQOO 11 in Lumajang, Indonesia.
