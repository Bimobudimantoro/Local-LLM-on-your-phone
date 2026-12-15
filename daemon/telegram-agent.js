#!/usr/bin/env node
// Daemon Telegram untuk agent lokal Bimo.
// Perintah masuk dari Telegram (hanya OWNER_ID), agent Pi berangkat kerja
// di ~/agent-work memakai model lokal, laporan dikirim balik.
// Tanpa dependency npm. Token dibaca dari ../.env, jangan pernah dibagikan.
const fs = require("fs");
const path = require("path");
const { spawn, execSync } = require("child_process");

const BASE = path.join(process.env.HOME, "agent-lokal");
const WORK = path.join(process.env.HOME, "agent-work");

// --- baca .env sederhana ---
const env = {};
try {
  for (const line of fs.readFileSync(path.join(BASE, ".env"), "utf8").split("\n")) {
    const m = line.match(/^\s*([A-Z_]+)\s*=\s*(.+?)\s*$/);
    if (m) env[m[1]] = m[2];
  }
} catch (e) {
  console.error("File .env tidak ketemu di " + BASE + ". Salin .env.example jadi .env lalu isi.");
  process.exit(1);
}
const TOKEN = env.TELEGRAM_BOT_TOKEN;
const OWNER = String(env.OWNER_ID || "");
if (!TOKEN || !OWNER) {
  console.error("TELEGRAM_BOT_TOKEN dan OWNER_ID wajib diisi di .env");
  process.exit(1);
}
const API = "https://api.telegram.org/bot" + TOKEN;

async function tg(method, body) {
  const r = await fetch(API + "/" + method, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body || {}),
  });
  return r.json();
}

async function kirim(chatId, text) {
  // Telegram membatasi 4096 karakter per pesan
  for (let i = 0; i < text.length; i += 3800) {
    await tg("sendMessage", { chat_id: chatId, text: text.slice(i, i + 3800) });
  }
}

function checkpointGit() {
  try {
    execSync("git rev-parse --git-dir", { cwd: WORK, stdio: "ignore" });
    const dirty = execSync("git status --porcelain", { cwd: WORK }).toString().trim();
    if (dirty) {
      execSync('git add -A && git commit -m "checkpoint sebelum tugas agent" --allow-empty', {
        cwd: WORK, stdio: "ignore",
      });
    }
  } catch (e) { /* bukan repo git, lewati */ }
}

let sibuk = false;
const antrean = [];

async function kerjakan(chatId, tugas, model) {
  sibuk = true;
  const provider = model === "gemma" ? "lokal-gemma" : "lokal-qwen";
  const modelId = model === "gemma" ? "gemma-4-e4b" : "qwen3.6-35b-a3b";
  await kirim(chatId, "Berangkat. Model " + modelId + ", tugas: " + tugas.slice(0, 200));
  checkpointGit();
  const mulai = Date.now();
  // Bungkus tugas dengan kontrak eksekusi, biar agent tidak balik
  // menjawab tutorial atau template teks.
  const perintah =
    "TUGAS DARI BIMO, kerjakan langsung sekarang memakai tools, " +
    "jangan jawab tutorial, jangan jawab template, jangan berhenti di rencana. " +
    "Selesai berarti sudah dites. Laporan akhir hanya berisi bukti nyata: " +
    "file yang berubah, output tes persisnya, dan blocker persisnya kalau gagal.\n\n" +
    tugas;
  const args = [
    "--print", "--no-session", "--no-approve",
    "--provider", provider, "--model", modelId,
    "--tools", "read,bash,edit,write,grep,find,ls",
    perintah,
  ];
  let out = "", err = "";
  const child = spawn("pi", args, { cwd: WORK, env: process.env });
  const batas = setTimeout(() => child.kill("SIGKILL"), 60 * 60 * 1000); // 60 menit
  child.stdout.on("data", (d) => { out += d; });
  child.stderr.on("data", (d) => { err += d; });
  child.on("close", async (code) => {
    clearTimeout(batas);
    const menit = ((Date.now() - mulai) / 60000).toFixed(1);
    let laporan = out.trim() || "(agent tidak mengeluarkan laporan)";
    if (code !== 0) laporan += "\n\n[exit " + code + "] " + err.trim().slice(-1000);
    await kirim(chatId, laporan + "\n\nSelesai dalam " + menit + " menit.");
    sibuk = false;
    const next = antrean.shift();
    if (next) kerjakan(next.chatId, next.tugas, next.model);
  });
}

async function main() {
  fs.mkdirSync(WORK, { recursive: true });
  console.log("Daemon agent lokal hidup. Owner:", OWNER);
  let offset = 0;
  for (;;) {
    try {
      const res = await tg("getUpdates", { offset, timeout: 50 });
      for (const u of res.result || []) {
        offset = u.update_id + 1;
        const msg = u.message;
        if (!msg || !msg.text) continue;
        if (String(msg.from.id) !== OWNER) continue; // orang lain diabaikan
        const chatId = msg.chat.id;
        const text = msg.text.trim();
        if (text === "/status") {
          let s = "";
          for (const port of [8090, 8081]) {
            try {
              const r = await fetch("http://127.0.0.1:" + port + "/health");
              s += "port " + port + ": " + (await r.text()).slice(0, 100) + "\n";
            } catch (e) { s += "port " + port + ": mati\n"; }
          }
          await kirim(chatId, s + (sibuk ? "Agent lagi kerja." : "Agent nganggur."));
          continue;
        }
        let model = "qwen", tugas = text;
        if (text.startsWith("/gemma ")) { model = "gemma"; tugas = text.slice(7); }
        if (sibuk) {
          antrean.push({ chatId, tugas, model });
          await kirim(chatId, "Agent lagi kerja, tugasmu masuk antrean nomor " + antrean.length + ".");
        } else {
          kerjakan(chatId, tugas, model);
        }
      }
    } catch (e) {
      console.error("getUpdates gagal:", e.message);
      await new Promise((r) => setTimeout(r, 5000));
    }
  }
}
main();
