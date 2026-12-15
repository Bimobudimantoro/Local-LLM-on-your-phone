# Tuning agent lokal iQOO 11, 15 Dec 2026

Aturan Bimo: setting menang bukan cuma tercepat, RAM harus aman dan tidak
memaksa swap terus. Alasan: SSD PC-nya pernah turun health 100 ke 19 persen
sesudah Gensyn swarm CPU-only di WSL jalan 9 bulan 24 jam. Cache repack
7,8 GB disimpan atas keputusan Bimo 15 Dec 16:18 WIB. Total agent lokal
sekitar 26 GB, model 18 GB plus cache 7,8 GB.

## Terbukti jalan

- Gemma 4 E4B, CTX=8192: task halo.txt selesai dengan tool write lalu read,
  konteks 19,2 persen.
- Qwen3.6-35B-A3B, POOL=60 CTX=4096 THREADS=4 BIAS=0.005: task qwen.txt
  selesai dengan write, read, ls -la, bukti 10 byte.

## Angka tuning Qwen, tes 100 token yang sama

| Setting | Load | Tes 100 token | Decode | Prompt | Hasil |
| --- | --- | --- | --- | --- | --- |
| POOL=100 CTX=16384 THREADS=4 | mati saat load | - | - | - | dibunuh Android |
| POOL=60 CTX=4096 THREADS=4 | 2m42d | 24,7d | 6,05 tok/s | 3,48 tok/s | baseline resmi |
| POOL=80 CTX=4096 THREADS=5 | 3m21d | 4m57d | 0,50 tok/s | 0,27 tok/s | gugur, swap |
| POOL=60 CTX=4096 THREADS=5 | 3m10d | 6m28d | 0,33 tok/s | - | gugur, thread kelima biangnya |
| POOL=80 CTX=4096 THREADS=4 | - | 32,5d | 4,43 tok/s | - | kalah dari pool 60 |
| POOL=40 CTX=4096 THREADS=4 | - | 28,5d | 4,48 tok/s | - | kalah dari pool 60 |
| POOL=60 CTX=8192 THREADS=4 BIAS=0.005 | - | 20,2d | 6,67 tok/s | - | RAM tersedia 7,3 GB |
| POOL=60 CTX=16384 THREADS=4 BIAS=0.005 | - | 17,6d | 7,60 tok/s | - | RAM tersedia 7,1 GB |
| POOL=60 CTX=32768 THREADS=4 BIAS=0.005 | - | 17,5d | 7,57 tok/s | - | RAM tersedia 7,3 GB |
| POOL=60 CTX=32768 THREADS=4 BIAS=0.01 | - | 16,0d | 8,51 tok/s | - | naik 41 persen dari baseline |
| POOL=60 CTX=32768 THREADS=4 BIAS=0.02 | - | 13,8d | 9,45 tok/s | - | naik 56 persen, kualitas belum dites di Pi |

## Kesimpulan sementara 15 Dec 17:02 WIB

Kandidat final: POOL=60 CTX=32768 THREADS=4 BIAS=0.02, decode 9,45 tok/s.
Threads 5 gugur total (0,33-0,50 tok/s), pool 40 dan 80 sama-sama sekitar
4,4 tok/s, konteks besar justru mempercepat selama pool 60. Yang belum
terbukti: kualitas jawaban pada BIAS=0.02, tes task Pi tuning-final.txt
belum dijalankan. Bimo minta zip terbaru dan update repo dengan README
interaktif plus image, dilakukan setelah dia sampai rumah (berangkat
nyetir pulang 15 Dec 17:03 WIB). Default paket belum diubah sampai tes
kualitas lolos dan Bimo sampai rumah.

Script `paket/bin/tuning-qwen.sh` menjalankan ronde berurutan dan mencatat
hasil ke `~/agent-lokal/tuning.log` di HP. Syntax dan mode --ukur-saja
tertes di komputer Jono lawan mock server 15 Dec 2026, belum tertes di HP.

## Update persiapan paket 15 Dec 18:01 WIB

Bimo sudah sampai rumah. Pi sedang menjalankan tes kualitas BIAS=0.02 lewat
task tuning-final.txt, hasil belum masuk saat catatan ini dibuat. Default
paket disiapkan ke POOL=60 CTX=32768 THREADS=4 BIAS=0.02, Gemma CTX=8192,
config Pi Qwen 32768 dan Gemma 8192. Ini persiapan yang bisa dibalik, bukan
klaim tes Pi lulus. Bila kualitas bias 0.02 gagal, fallback terukur adalah
BIAS=0.01 (8,51 tok/s) atau BIAS=0.005 (7,57 tok/s).
