# Build report 2: rebuild -mcpu=cortex_a55 (perbaikan Illegal instruction)

Dibangun 15 Dec 2026 di komputer Jono (x86_64, Ubuntu 24.04, cmake 3.28.3),
cross-compile zig resmi. Rebuild dari `../build/BUILD-REPORT.md` dengan SATU
perubahan: wrapper compiler memakai `-mcpu=cortex_a55` persis repo
smolmaxxing, bukan `-mcpu=cortex_x3`.

Alasan: binary build pertama mati di iQOO 11 Bimo (Snapdragon 8 Gen 2)
dengan `Illegal instruction`, exit 132, saat `--help`, log kosong.
Disassembly membuktikan sebabnya: binary lama mengandung 14.021 instruksi
dengan register SVE z0-z31 dan 1.841 instruksi register predikat p,
padahal Snapdragon 8 Gen 2 tidak mengimplementasikan SVE/SVE2.
`-mcpu=cortex_x3` membuat compiler bebas mengeluarkan SVE.

## Hasil

| File | Ukuran (byte) | sha256 |
|---|---:|---|
| `llama-server-smol` | 12.588.000 | `babe7b0dd30dcd3a0bf69b4d06e4a73e84acf054c0bb46dd057a0e613b609146` |
| `llama-bench-smol` | 9.537.176 | `185e02af56c3e578f58d83e505ac1c254c0c52a3bab48781d70fe9dd10cf0a4c` |
| `llama-server` | 14.370.912 | `341240d94a856521e024624ef031042f087581e88032b8a4e815052e4877c793` |

`file` untuk ketiganya:

```
ELF 64-bit LSB executable, ARM aarch64, version 1 (SYSV), statically linked, stripped
```

Ukuran sebelum strip: llama-server-smol 176.065.896, llama-bench-smol
128.786.480, llama-server 195.272.616 byte. Strip memakai `llvm-strip-23`.

## Verifikasi SVE (llvm-objdump-23 -d, grep register z dan p)

| Binary | Instruksi register z (SVE) | Instruksi register p (predikat SVE) |
|---|---:|---:|
| build2/llama-server-smol | 0 | 0 |
| build2/llama-bench-smol | 0 | 0 |
| build2/llama-server | 0 | 0 |
| build/llama-server-smol (lama, mati di HP) | 14.021 | 1.841 |

Konsekuensi lain dari cortex_a55, apa adanya:

- Kernel i8mm hilang: instruksi `smmla/ummla/usmmla` di binary baru 0
  (binary lama 304). Snapdragon 8 Gen 2 sebenarnya mendukung i8mm, tapi
  cortex_a55 tidak, jadi jalur itu tidak terkompilasi. Ini harga
  kesederhanaan dan keamanan; kecepatan bisa sedikit di bawah potensi
  i8mm, belum diukur.
- Dotprod tetap ada: 4.737 instruksi `sdot/udot` di llama-server-smol baru.
- cmake kedua build: `HAVE_DOTPROD - Success`,
  `HAVE_FP16_VECTOR_ARITHMETIC - Success`, `HAVE_SVE - Failed`,
  `HAVE_MATMUL_INT8 - Failed`, `HAVE_SME - Failed`. Di build lama
  HAVE_MATMUL_INT8 Success karena cortex_x3.

Cek string: `llama-server-smol` dan `llama-bench-smol` mengandung
`GGML_MOE_PAGER` dan `GGML_REPACK_CACHE` (masing-masing 1).
`llama-server` upstream tidak mengandung keduanya (0, memang bukan patch)
dan mengandung string `gemma4-*`.

## Versi dan commit (sama persis build pertama)

- zig **0.17.1** resmi, tarball sha256
  `3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a`
  terverifikasi cocok sebelum ekstrak.
- ninja 1.13.2 dari pip ke folder scratch.
- smol: llama.cpp `8642541b255bfb5dc39cd351a178be09013a55d6` + patch
  `patches/llama.cpp-v0.8.0-tvbox.patch` dari smolmaxxing
  `c600635b4e23d8c53ee84e35b7d3c320c7b13ed6`, terpasang bersih
  (satu warning whitespace).
- upstream: llama.cpp `0da2b846c5ab3a009f8ee022e065c95a3c4f4ac4`.
- Wrapper zigcc sama seperti build pertama kecuali `-mcpu=cortex_a55`.
- Flags cmake sama persis, termasuk `-DLLAMA_USE_PREBUILT_UI=OFF`
  (tidak ada Web UI bawaan, API OpenAI-compatible penuh),
  `-DGGML_CPU_ARM_ARCH=armv8.2-a+dotprod+fp16`, static musl.
- Build: smol 230/230 langkah, upstream 192/192, keduanya exit 0.

## Caveat

1. Scratch di `build2/.scratch/` dihapus setelah selesai.
2. Belum uji jalan di HP: tidak ada qemu-aarch64 di komputer ini.
   Bukti tidak ada SVE kuat, tapi `--help` di iQOO 11 tetap uji pertama
   yang menentukan.
3. Load model Qwen/Gemma dan mmproj belum diuji dengan binary ini.
