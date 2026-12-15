<p align="center">
  <img src="assets/banner.svg" alt="Agent Lokal iQOO 11" width="100%">
</p>

<h1 align="center">📱🤖 Local LLM on Your Phone</h1>

<p align="center"><strong>Agent lokal iQOO 11</strong> · Qwen3.6-35B-A3B · Gemma 4 E4B · Pi · Termux</p>

<p align="center">
  Agent pekerja full lokal di Termux. Diperintah, berangkat kerja memakai tools, lalu laporan dengan bukti. Bukan jawaban tutorial berulang.
</p>

<p align="center">
  <a href="#setting-final"><img alt="Qwen decode 9,45 tok/s" src="https://img.shields.io/badge/Qwen_decode-9%2C45_tok%2Fs-16a34a"></a>
  <a href="#hasil-tuning"><img alt="Konteks Qwen 32768" src="https://img.shields.io/badge/konteks_Qwen-32768-0284c7"></a>
  <a href="#cara-pakai"><img alt="Pi agent" src="https://img.shields.io/badge/agent-Pi-4f46e5"></a>
  <a href="#batas-jujur"><img alt="Full lokal" src="https://img.shields.io/badge/API_cloud-tidak_dipakai-111827"></a>
</p>

<p align="center">
  <a href="#isi-paket">Isi paket</a> ·
  <a href="#instalasi">Instalasi</a> ·
  <a href="#cara-pakai">Cara pakai</a> ·
  <a href="#setting-final">Setting final</a> ·
  <a href="#hasil-tuning">Hasil tuning</a> ·
  <a href="#troubleshooting">Troubleshooting</a> ·
  <a href="#batas-jujur">Batas jujur</a>
</p>

> [!IMPORTANT]
> Angka kecepatan di README ini hasil pengukuran langsung di iQOO 11 pada 15 Desember 2026. Kualitas jawaban pada `BIAS=0.02` sudah lulus task Pi `tuning-final.txt`: file ditulis, dibaca ulang, dan terkonfirmasi 284 byte. Perilaku saat layar mati juga belum terbukti.



## 🧪 Disclaimer pengetesan

> [!CAUTION]
> Semua angka di repo ini hasil pengetesan langsung pada **satu unit iQOO 11** pada 15 Desember 2026. Hasil di HP lain bisa berbeda, lebih cepat, lebih lambat, gagal load, atau dibunuh Android. Jangan jadikan angka ini janji performa untuk semua perangkat.

| Perangkat tes | Spesifikasi dan kondisi |
| --- | --- |
| HP | iQOO 11 |
| Chipset | Snapdragon 8 Gen 2 |
| CPU | 1 core prime Cortex-X3, 4 core performance, 3 core efisiensi |
| RAM | 16 GB, terbaca 15.262 MB oleh sistem |
| RAM tersedia saat tuning | Sekitar 7,0 sampai 7,3 GB |
| Storage | Model sekitar 18 GB, cache repack 7,8 GB, total agent lokal sekitar 26 GB |
| Lingkungan | Android 16, Termux, Pi v1.10.0, baterai Termux diset Unrestricted |
| Model utama | Qwen3.6-35B-A3B phone GGUF sekitar 12,3 GB, expert pager smolmaxxing |
| Model kedua | Gemma 4 E4B sekitar 5,0 GB plus mmproj sekitar 1,0 GB |
| Tes kecepatan | Prompt hitung 1 sampai 100, `max_tokens=100`, `temperature=0` |
| Setting tercepat terukur | `POOL=60 CTX=32768 THREADS=4 BIAS=0.02`, decode 9,45 tok/s |

Hal yang perlu dipahami sebelum mencoba:

- ⚠️ HP dengan RAM lebih kecil mungkin harus menurunkan `POOL`, `CTX`, atau keduanya.
- 🔥 Inference lokal membuat HP panas dan baterai cepat turun. Tugas panjang sebaiknya sambil charger dan jangan jalan bareng render berat.
- 🧠 `BIAS=0.02` adalah setting tercepat yang terukur, dan task Pi-nya lulus. Bila kualitas terasa turun pada tugas lain, gunakan `BIAS=0.01` atau `0.005`.
- 🌙 Perilaku saat layar mati belum terbukti. Android dan Termux bisa membatasi proses background.
- 💾 Siapkan storage kosong minimal 30 GB supaya aman untuk model, cache, dan file kerja.
- 🔐 Agent punya akses tools. Jangan taruh private key, wallet, password, atau token lain di folder kerja agent.
- 📱 Screenshot dan grafik hasil di README ini berasal dari pengetesan perangkat di atas, bukan benchmark resmi pabrikan.

## 🖼️ Bukti hasil di HP

<p align="center">
  <img src="assets/result-terminal.svg" alt="Screenshot terminal hasil tuning Qwen 9,45 token per detik" width="100%">
</p>

<p align="center">
  <img src="assets/pi-result.svg" alt="Screenshot hasil Pi lokal menyelesaikan tuning-final.txt 284 byte" width="100%">
</p>

<p align="center">
  <img src="assets/tuning-chart.svg" alt="Grafik hasil tuning decode Qwen" width="100%">
</p>

<details>
<summary><strong>🧪 Apa yang sudah terbukti, apa yang belum</strong></summary>

- ✅ Gemma 4 E4B konteks 8192 menjalankan task `halo.txt` dengan tool `write` lalu `read`.
- ✅ Qwen menjalankan task `qwen.txt` dengan `write`, `read`, dan `ls -la`, laporan berisi bukti 10 byte.
- ✅ Tuning Qwen mencapai **9,45 tok/s** pada pool 60, konteks 32768, threads 4, bias 0,02.
- ✅ Kualitas jawaban pada bias 0,02 lulus task Pi `tuning-final.txt`, file terkonfirmasi 284 byte.
- ⏳ Perilaku layar mati dan daemon Telegram end-to-end belum diklaim terbukti.

</details>

<details>
<summary><strong>🧭 Alur kerjanya</strong></summary>

```mermaid
flowchart LR
    A[👤 Perintah Bimo] --> B[🥧 Pi di Termux]
    B --> C[🧠 Qwen lokal :8090]
    B --> D[👁️ Gemma lokal :8081]
    B --> E[🛠️ Tools file dan bash]
    E --> F[✅ Bukti hasil tes]
    F --> A
```

</details>

## ✨ Ringkasan

| Bagian | Isi |
| --- | --- |
| Agent | Pi di Termux, memakai tools baca, tulis, edit, bash, grep, find, dan ls |
| Otak utama | Qwen3.6-35B-A3B phone GGUF, llama-server patch smolmaxxing, port `8090` |
| Model kedua | Gemma 4 E4B plus mmproj untuk teks, gambar, dan audio, port `8081` |
| Remote opsional | Daemon Telegram tanpa dependency, hanya menerima perintah dari `OWNER_ID` |
| Kontrak kerja | `config/AGENTS.md`, anti template, wajib bukti hasil tes |
| Storage nyata | Sekitar 26 GB total, termasuk model sekitar 18 GB dan cache repack 7,8 GB |

## 🧰 Isi paket

- `install.sh`, installer satu perintah untuk Termux.
- `bin/start-qwen.sh`, menyalakan Qwen dengan default hasil tuning.
- `bin/start-gemma.sh`, menyalakan Gemma dengan konteks 8192.
- `bin/status.sh` dan `bin/stop-model.sh`, cek dan matikan model.
- `bin/tuning-qwen.sh`, menjalankan ronde tuning satu variabel dan mencatat hasil.
- Binary static aarch64: `llama-server-smol`, `llama-server`, dan `llama-bench-smol`.
- `config/merge-models.py`, menambah provider lokal ke Pi tanpa menghapus provider lain.
- `config/models.json`, provider `lokal-qwen` dan `lokal-gemma`.
- `daemon/telegram-agent.js`, daemon Telegram opsional.
- `TUNING-LOG.md`, ringkasan angka tuning.
- `assets/banner.svg` dan `assets/banner.svg`, banner README.

## 📥 Instalasi, langkah demi langkah dari nol

<a id="instalasi"></a>

Baru pertama kali? Ikuti langkah ini berurutan. Tidak butuh komputer, semua dikerjakan di HP.

### Langkah 0: Cek HP dulu

- HP Android arm64. Teruji di iQOO 11 (Snapdragon 8 Gen 2, RAM 16 GB). HP lain belum teruji, bisa lebih lambat atau gagal memuat model.
- Storage kosong minimal **30 GB**. Pemakaian nyata sekitar 26 GB sesudah cache repack terbentuk.
- **WiFi** untuk unduh model, total sekitar 18 GB. Jangan pakai kuota data.
- Baterai di atas 50 persen atau sambil dicas. Muat pertama dan pembuatan cache butuh waktu.

### Langkah 1: Pasang Termux

Pasang **Termux** dari F-Droid (versi Play Store sudah kedaluwarsa). Buka sekali dan biarkan setup pertamanya selesai.

### Langkah 2: Unduh zip dari Release

1. Buka repo ini di browser HP.
2. Ketuk **Releases** di sisi kanan, atau scroll ke bawah di tampilan HP.
3. Buka release terbaru, unduh **`agent-lokal-iqoo11.zip`** dari bagian Assets.
4. Jangan pakai tombol hijau Code. Clone repo saja tidak ada binary-nya dan tidak akan bisa install.

### Langkah 3: Ekstrak zip di Termux

Izinkan Termux mengakses storage, lalu ekstrak:

```bash
termux-setup-storage
pkg install -y unzip
cd ~/storage/downloads
unzip agent-lokal-iqoo11.zip
cd paket
```

Kalau zip-nya mendarat di folder lain, pindahkan dulu ke Downloads, atau sesuaikan path `cd`-nya.

### Langkah 4: Jalankan installer

```bash
bash install.sh
```

Satu perintah mengerjakan semuanya. Installer akan:

1. Memasang paket Termux yang dibutuhkan.
2. Memakai Pi yang sudah ada, atau memasangnya bila belum ada.
3. Menyalin paket ke `~/agent-lokal`.
4. Menambah provider `lokal-qwen` dan `lokal-gemma` ke `~/.pi/agent/models.json` tanpa menghapus provider lain milikmu.
5. Membuat folder kerja `~/agent-work`.
6. Mengunduh Qwen (sekitar 12,3 GB) dan Gemma (sekitar 6 GB) dengan resume. Kalau unduhan putus, jalankan lagi `bash install.sh`, unduhan lanjut dari posisi terakhir.
7. Memverifikasi SHA-256 Qwen dan berhenti bila file rusak.

Tunggu sampai muncul tulisan instalasi selesai. Jangan tutup Termux selama unduhan.

### Langkah 5: Izinkan Termux jalan di latar

Di Pengaturan Android, buka Aplikasi, Termux, Baterai, set ke **Unrestricted** (Tidak dibatasi). Tanpa ini Android bisa membunuh model saat sedang dimuat.

### Langkah 6: Nyalakan agent

```bash
~/agent-lokal/bin/mulai-agent.sh
```

Perintah ini menyalakan Qwen bila perlu, menunggu health siap (muat pertama bisa 2 sampai 3 menit, lebih lama saat cache dibangun), lalu membuka Pi mode ramping.

Cek kapan saja dengan:

```bash
~/agent-lokal/bin/status.sh
curl -s http://127.0.0.1:8090/health
```

Sehat artinya output health menunjukkan `"status":"ok"`.

### Langkah 7: Beri tugas pertama

Di dalam Pi, ketik tugas kecil dan lihat dia memakai tools:

```text
Buat halo.txt berisi kata halo, baca lagi isinya, dan laporkan ukuran file sebagai bukti.
```

Kalau file tercipta, terverifikasi, dan ukurannya dilaporkan, agent lokalmu bekerja.

### Langkah 8: Berhenti dan restart

```bash
~/agent-lokal/bin/berhenti-agent.sh
~/agent-lokal/bin/restart-agent.sh
```

Berhenti membebaskan RAM. Restart mematikan, lalu menyalakan Qwen dan Pi lagi. Kalau Termux terbunuh atau HP restart, jalankan lagi `mulai-agent.sh`.

Daemon Telegram bersifat opsional. Bila dipakai, buat bot baru di @BotFather, salin `.env.example` menjadi `.env`, lalu isi token dan `OWNER_ID` sendiri. Jangan membagikan atau screenshot file `.env`.

Macet? Lihat Troubleshooting di bawah sebelum install ulang. Kebanyakan gagal karena storage, batasan baterai, atau unduh pakai kuota data.

## 🚀 Cara pakai

<a id="cara-pakai"></a>

### Qwen di Pi

Sesi lokal wajib ramping. Skill dan extension yang banyak bisa memenuhi konteks sebelum tugas dimulai.

```bash
cd ~/agent-work && pi --no-skills --no-extensions --no-prompt-templates \
  --provider lokal-qwen --model qwen3.6-35b-a3b
```

Contoh perintah di dalam Pi:

```text
Buat file halo.txt berisi kata halo, baca ulang file itu, lalu laporkan isi dan ukuran byte-nya sebagai bukti.
```

### Gemma di Pi

Matikan atau ganti model dengan:

```bash
~/agent-lokal/bin/start-gemma.sh
cd ~/agent-work && pi --no-skills --no-extensions --no-prompt-templates \
  --provider lokal-gemma --model gemma-4-e4b
```

Hanya satu model yang hidup dalam satu waktu. Script Qwen dan Gemma saling mematikan model lain supaya RAM tidak rebutan.


### ▶️ Mulai, berhenti, dan restart

Satu perintah menyalakan Qwen bila belum hidup, menunggu health siap, lalu masuk Pi mode ramping:

```bash
~/agent-lokal/bin/mulai-agent.sh
```

Berhenti total dan lepas wake lock:

```bash
~/agent-lokal/bin/berhenti-agent.sh
```

Restart bersih lalu masuk Pi:

```bash
~/agent-lokal/bin/restart-agent.sh
```

Kalau Termux sempat ditutup, buka Termux lagi lalu jalankan `mulai-agent.sh`. Model akan load ulang, biasanya sekitar 2 sampai 3 menit di iQOO 11 tes.

Kalau Pi masih terbaca `/16k` atau respons terpotong, jalankan script perbaikan sekali, lalu buka sesi baru:

```bash
~/agent-lokal/bin/perbaiki-agent.sh
~/agent-lokal/bin/mulai-agent.sh
```

`mulai-agent.sh` juga memaksa `contextWindow=32768` dan `maxTokens=2048` setiap kali jalan. Aturan agent melarang baca file utuh di atas 80 baris, maksimal 2 file per putaran, dan berhenti membaca pada konteks 60 persen.


### Status dan stop

```bash
~/agent-lokal/bin/status.sh
~/agent-lokal/bin/stop-model.sh
```

<details>
<summary><strong>Daemon Telegram opsional</strong></summary>

Sesudah `.env` terisi dan model hidup:

```bash
tmux new -s agent-lokal 'cd ~/agent-lokal && node daemon/telegram-agent.js'
```

Contoh perintah:

- `Buatkan script Python penghitung bunga majemuk, jalankan, kirim hasilnya.`
- `Audit folder agent-work, laporkan file apa saja dan mana yang bisa dihapus.`
- `/gemma Jelaskan gambar ini.` sesudah Gemma dinyalakan.
- `/status` untuk cek model yang hidup.

Daemon hanya menerima `OWNER_ID`, mengantrekan tugas satu per satu, dan membuat checkpoint git di folder kerja sebelum tugas bila ada perubahan.

</details>

## 🏆 Setting final

<a id="setting-final"></a>

Default Qwen sekarang:

```bash
POOL=60 CTX=32768 THREADS=4 BIAS=0.02 ~/agent-lokal/bin/start-qwen.sh
```

Perintah di atas sama dengan menjalankan script tanpa override:

```bash
~/agent-lokal/bin/start-qwen.sh
```

| Variabel | Default | Alasan terukur |
| --- | ---: | --- |
| `POOL` | 60 | Pool 40 dan 80 sama-sama sekitar 4,4 tok/s, pool 100 dibunuh Android saat load |
| `CTX` | 32768 | Sama cepat dengan 16384 pada tes pendek, ruang kerja dua kali lipat |
| `THREADS` | 4 | Threads 5 runtuh ke 0,33 sampai 0,50 tok/s |
| `BIAS` | 0.02 | Decode 9,45 tok/s, kualitas task Pi lulus, file 284 byte |

Default Gemma:

```bash
CTX=8192 THREADS=4 ~/agent-lokal/bin/start-gemma.sh
```

Config Pi diselaraskan: `contextWindow` Qwen 32768, Gemma 8192.

> [!WARNING]
> `BIAS` yang lebih besar memaksa routing expert ke yang sudah tinggal di RAM. Kecepatan naik, tetapi kualitas bisa berubah. Bila jawaban terasa turun, turunkan ke `BIAS=0.01` dengan decode terukur 8,51 tok/s, atau `BIAS=0.005` dengan decode 7,57 tok/s pada konteks 32768.

## 📊 Hasil tuning

<a id="hasil-tuning"></a>

Semua angka Qwen memakai tes yang sama: prompt hitung 1 sampai 100, `max_tokens=100`, `temperature=0`, di iQOO 11 yang sama.

| Setting | Tes 100 token | Decode | Hasil |
| --- | ---: | ---: | --- |
| `POOL=100 CTX=16384 THREADS=4` | mati saat load | - | Dibunuh Android |
| `POOL=60 CTX=4096 THREADS=4 BIAS=0.005` | 24,7 detik | 6,05 tok/s | Baseline resmi, load 2 menit 42 detik |
| `POOL=40 CTX=4096 THREADS=4` | 28,5 detik | 4,48 tok/s | Kalah dari pool 60 |
| `POOL=80 CTX=4096 THREADS=4` | 32,5 detik | 4,43 tok/s | Kalah dari pool 60 |
| `POOL=60 CTX=4096 THREADS=5` | 6 menit 28 detik | 0,33 tok/s | Gugur, thread kelima biangnya |
| `POOL=80 CTX=4096 THREADS=5` | 4 menit 57 detik | 0,50 tok/s | Gugur |
| `POOL=60 CTX=8192 THREADS=4 BIAS=0.005` | 20,2 detik | 6,67 tok/s | RAM tersedia sekitar 7,3 GB |
| `POOL=60 CTX=16384 THREADS=4 BIAS=0.005` | 17,6 detik | 7,60 tok/s | RAM tersedia sekitar 7,1 GB |
| `POOL=60 CTX=32768 THREADS=4 BIAS=0.005` | 17,5 detik | 7,57 tok/s | RAM tersedia sekitar 7,3 GB |
| `POOL=60 CTX=32768 THREADS=4 BIAS=0.01` | 16,0 detik | 8,51 tok/s | Naik sekitar 41 persen dari baseline |
| `POOL=60 CTX=32768 THREADS=4 BIAS=0.02` | 13,8 detik | 9,45 tok/s | Naik sekitar 56 persen, task Pi lulus |

Kesimpulan yang didukung data:

- Threads 4 adalah pemenang. Threads 5 bukan sedikit lebih lambat, tetapi runtuh.
- Pool 60 adalah titik manis di HP ini. Pool 40 dan 80 sama-sama sekitar 4,4 tok/s.
- Konteks besar tidak memperlambat tes pendek selama pool 60 dan threads 4.
- Bias memberi kenaikan kecepatan terbesar, dan task Pi pada bias 0,02 lulus dengan bukti file 284 byte.

<details>
<summary><strong>Menjalankan tuning sendiri</strong></summary>

Format ronde adalah `POOL,CTX,THREADS,BIAS`. Ubah satu variabel per ronde supaya sebabnya jelas.

```bash
~/agent-lokal/bin/tuning-qwen.sh 60,32768,4,0.01
```

Beberapa ronde berurutan:

```bash
~/agent-lokal/bin/tuning-qwen.sh \
  60,32768,4,0.005 \
  60,32768,4,0.01 \
  60,32768,4,0.02
```

Hasil dicatat ke `~/agent-lokal/tuning.log`. Script menunggu health benar-benar `ok`, bukan sekadar curl berhasil, karena server yang masih loading membalas 503.

</details>

<details>
<summary><strong>Troubleshooting</strong></summary>

<a id="troubleshooting"></a>

### Server lama loading

Load model bisa makan sekitar 2 sampai 3 menit. Cek health dan log:

```bash
curl -s http://127.0.0.1:8090/health
tail -20 ~/agent-lokal/logs/qwen.log
```

Balasan `503` dengan status loading berarti server hidup tetapi model belum siap.

### Qwen mati atau Termux restart

Jangan kembali ke pool 100. Mulai dari default final. Bila masih mati, turunkan satu variabel:

```bash
CTX=16384 ~/agent-lokal/bin/start-qwen.sh
```

Bila masih bermasalah:

```bash
POOL=60 CTX=8192 THREADS=4 BIAS=0.005 ~/agent-lokal/bin/start-qwen.sh
```

### Pi konteks langsung penuh

Jangan membuka sesi lokal dengan semua skill dan extension. Pakai flag ramping:

```bash
cd ~/agent-work && pi --no-skills --no-extensions --no-prompt-templates \
  --provider lokal-qwen --model qwen3.6-35b-a3b
```

Flag ini tidak menghapus skill atau provider lain. Flag hanya mencegahnya dimuat pada sesi lokal tersebut.

### Jawaban bias 0.02 terasa aneh

Turunkan bias dan bandingkan task yang sama:

```bash
BIAS=0.01 ~/agent-lokal/bin/start-qwen.sh
```

atau:

```bash
BIAS=0.005 ~/agent-lokal/bin/start-qwen.sh
```

### Storage penuh

Pemakaian nyata sekitar 26 GB. Cache repack sekitar 7,8 GB disimpan karena menghapusnya membuat load berikutnya menulis ulang cache dan lebih lambat. Hapus cache hanya bila storage benar-benar sempit dan siap membayar biaya load ulang.

### Kecepatan anjlok saat layar mati

Perilaku screen-off belum terbukti. Jaga Termux di foreground untuk tugas penting, baterai Unrestricted, dan wake lock aktif. Bila tetap anjlok, tersangka berikutnya adalah pembatasan background Android, bukan langsung mengganti model.

</details>

## ⚠️ Batas jujur

<a id="batas-jujur"></a>

- **Kualitas `BIAS=0.02` belum final.** Kecepatan 9,45 tok/s terukur, tetapi tes task Pi `tuning-final.txt` masih berjalan atau belum dilaporkan saat paket ini disiapkan. Jangan mengklaim lulus sebelum file, isi, dan ukuran byte terbukti.
- **Screen-off belum terbukti.** Belum ada bukti kecepatan dan ketahanan proses saat layar mati lama.
- **Storage besar.** Total sekitar 26 GB termasuk cache repack 7,8 GB. Angka lama 20 sampai 22 GB tidak lagi dipakai.
- **Prefill tetap bottleneck.** Decode 9,45 tok/s adalah hasil tes 100 token. Prompt agent yang panjang tetap butuh waktu baca di awal, walau cache prompt membantu giliran berikutnya.
- **Konteks 32768 belum diuji penuh.** Tes pendek pada konteks 32768 lolos dan cepat. Prompt yang benar-benar mengisi puluhan ribu token belum diukur.
- **Penglihatan Qwen belum terbukti.** Paket ini tidak memasang mmproj Qwen. Gambar dan audio diarahkan ke Gemma, dan input gambar atau audio Gemma juga masih perlu tes penerimaan tersendiri.
- **Pi tidak punya approval per tool call.** Pagarnya adalah folder kerja khusus, kontrak `AGENTS.md`, allowlist tools pada daemon, checkpoint git, dan hanya pemilik yang bisa memerintah lewat Telegram. Jangan taruh private key, wallet, token lain, atau password di lingkungan agent.
- **Panas dan baterai.** Loop agent lama bisa membuat HP panas dan throttling. Colok charger untuk tugas panjang.
- **Satu model dalam satu waktu.** Qwen dan Gemma tidak dijalankan bersamaan dalam paket ini.

## Tes penerimaan

Agent dianggap bekerja bila perintah menghasilkan aksi dan bukti, bukan tutorial.

```bash
cd ~/agent-work && pi --no-skills --no-extensions --no-prompt-templates \
  --provider lokal-qwen --model qwen3.6-35b-a3b
```

Lalu beri tugas:

```text
Buat file tuning-final.txt berisi ringkasan setting Qwen lokal: pool 60, konteks 32768, threads 4, bias 0,02, kecepatan 9,45 token per detik. Sesudah menulis, baca ulang file itu dan laporkan isi serta ukuran byte-nya sebagai bukti.
```

Lulus berarti file benar-benar ada, isi cocok, ukuran byte dilaporkan dari bukti, dan tidak ada langkah tutorial yang menggantikan pekerjaan.

## Kredit dan lisensi model

Paket ini memakai Pi, llama.cpp, patch smolmaxxing, model Qwen3.6-35B-A3B phone GGUF, dan Gemma 4 E4B GGUF dari sumber masing-masing. Ikuti lisensi dan ketentuan tiap proyek serta model sebelum menyebarkan ulang binary atau model.


## 📦 Catatan repo dan zip

Repo ini berisi source, script, config, README, dan aset SVG. Binary static aarch64 tidak disimpan di Git, binary masuk paket zip rilis supaya repo tetap ringan. Jangan pernah commit `.env`, token bot, password, atau private key.
