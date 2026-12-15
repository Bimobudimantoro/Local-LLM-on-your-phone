# Build report: llama-server static aarch64 musl untuk iQOO 11

Dibangun 15 Dec 2026 di komputer Jono (x86_64, Ubuntu 24.04, cmake 3.28.3),
cross-compile dengan zig resmi. Binary belum diuji jalan di HP (tidak ada
qemu-aarch64 di komputer ini), verifikasi hanya `file`, ukuran, sha256, dan
cek string fitur.

## Hasil

| File | Ukuran (byte) | sha256 |
|---|---:|---|
| `llama-server-smol` | 11.759.632 | `1e9e294d2dd5dd94f0a731e5f8db783b510e63505435663209548ca5659fe190` |
| `llama-bench-smol` | 8.833.240 | `31d06333fc0f514e57580d645b6ae4a83a5a1d808392fb7fae7702fe34b241c5` |
| `llama-server` | 13.413.088 | `b18c425f9672d662dc4eebb81a2de88a2a2bf96fe3be63434022aa4d11916f3f` |

`file` untuk ketiganya:

```
ELF 64-bit LSB executable, ARM aarch64, version 1 (SYSV), statically linked, stripped
```

Ukuran sebelum strip: llama-server-smol 170.341.064, llama-bench-smol
124.024.808, llama-server 189.224.480 byte. Strip memakai `llvm-strip-23`
(zig objcopy --strip-all gagal: `error: unimplemented`).

Cek string: `llama-server-smol` mengandung `GGML_MOE_PAGER` dan
`GGML_REPACK_CACHE` (fitur patch smolmaxxing ada). `llama-server` upstream
mengandung string arsitektur `gemma4-*` (dukungan Gemma 4 ada di source-nya;
load model Gemma 4 E4B + mmproj belum diuji).

## Versi dan commit

- zig **0.17.1** resmi dari ziglang.org, tarball linux x86_64, sha256
  tarball terverifikasi cocok dengan index resmi
  (`3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a`).
- ninja 1.13.2 dari pip (`pip install --target` ke folder scratch).
- **llama-server-smol / llama-bench-smol**: llama.cpp commit
  `8642541b255bfb5dc39cd351a178be09013a55d6` (28 Oct 2026, "bump version to
  0.8.0") + patch `patches/llama.cpp-v0.8.0-tvbox.patch` dari
  hyperionaidev/smolmaxxing commit
  `c600635b4e23d8c53ee84e35b7d3c320c7b13ed6`. Patch terpasang bersih dengan
  `git apply` (satu warning whitespace saja).
- **llama-server**: llama.cpp master
  `0da2b846c5ab3a009f8ee022e065c95a3c4f4ac4` (14 Dec 2026), clone dangkal.

## Perintah inti

Wrapper compiler (mengikuti pola `zigcc/` repo smolmaxxing: buang flag
`-march=*` dari ggml karena zig menolaknya, target musl). Satu penyesuaian:
repo memakai `-mcpu=cortex_a55` (TV box), di sini `-mcpu=cortex_x3` karena
targetnya Snapdragon 8 Gen 2; semua core-nya (X3/A715/A710/A510) mendukung
i8mm, dan cmake mengonfirmasi `HAVE_MATMUL_INT8 - Success`,
`HAVE_FP16_VECTOR_ARITHMETIC - Success`, `HAVE_SME - Failed`.

```sh
# zigcc/cc dan zigcc/c++ (cc diganti c++ untuk C++)
#!/bin/sh
for a in "$@"; do shift; case "$a" in -march=*) ;; *) set -- "$@" "$a";; esac; done
exec <zig> cc -target aarch64-linux-musl -mcpu=cortex_x3 "$@"
```

```sh
cmake -S llama.cpp -B build -G Ninja \
  -DCMAKE_SYSTEM_NAME=Linux -DCMAKE_SYSTEM_PROCESSOR=aarch64 \
  -DCMAKE_C_COMPILER=$PWD/zigcc/cc -DCMAKE_CXX_COMPILER=$PWD/zigcc/c++ \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_EXE_LINKER_FLAGS=-static \
  -DBUILD_SHARED_LIBS=OFF -DGGML_NATIVE=OFF \
  -DGGML_CPU_ARM_ARCH=armv8.2-a+dotprod+fp16 -DGGML_OPENMP=OFF \
  -DLLAMA_OPENSSL=OFF -DLLAMA_BUILD_TESTS=OFF -DLLAMA_USE_PREBUILT_UI=OFF
ninja -C build -j3 llama-server llama-bench   # smol
ninja -C build -j3 llama-server               # upstream
llvm-strip-23 <binary>
```

## Kegagalan dan penyesuaian, apa adanya

1. `/tmp` di komputer ini hanya 512 MB (tmpfs), tidak muat zig + source +
   build. Scratch dipakai di `build/.scratch/` dan dihapus setelah selesai.
2. Ekstrak tarball zig memunculkan ribuan error tar
   `Cannot change ownership to uid 1000: Operation not permitted`, tapi semua
   file terekstrak dan `zig version` jalan (0.17.1).
3. `git fetch origin 8642541` gagal (`couldn't find remote ref`), jadi full
   SHA dicari lewat GitHub API lalu fetch dangkal per SHA, berhasil.
4. Build smol pertama gagal di langkah "Provisioning UI assets": UI prebuilt
   dari HF bucket tidak lengkap (missing index.html, manifest, dll).
   Solusi: `-DLLAMA_USE_PREBUILT_UI=OFF` dan hapus folder `dist` basi.
   Konsekuensi: **kedua llama-server tidak punya Web UI bawaan**, API
   OpenAI-compatible tetap jalan penuh. Buat agent itu tidak masalah.
5. `zig objcopy --strip-all` gagal (`error: unimplemented`), diganti
   `llvm-strip-23` yang sudah ada di sistem.
6. Belum ada uji jalan: tidak ada qemu-aarch64, dan model belum diunduh.
   Uji pertama harus di iQOO 11: `./llama-server-smol --help`, lalu load
   model kecil dulu sebelum Qwen 12,3 GB.

Catatan runtime dari docs/phone.md repo smolmaxxing: binary phone dijalankan
dari `/data/local/tmp/llm/bin/` lewat adb shell dengan env
`GGML_MOE_PAGER=1` dan kawan-kawannya. Di Termux, binary static musl ini
juga bisa jalan langsung dari folder home Termux karena tidak butuh library
sistem, tapi itu belum diuji di HP Bimo.
