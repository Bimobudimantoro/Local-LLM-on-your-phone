#!/usr/bin/env python3
"""Menambah provider model lokal ke ~/.pi/agent/models.json Pi.

Provider dan model lain yang sudah ada TIDAK dihapus dan tidak diubah.
Hanya kunci lokal-qwen dan lokal-gemma yang ditambah atau diperbarui.
File lama dibackup ke models.json.bak sebelum ditulis.
"""
import json
import os
import shutil
import sys

BARU = {
    "lokal-qwen": {
        "name": "Qwen3.6 35B A3B lokal (smolmaxxing)",
        "baseUrl": "http://127.0.0.1:8090/v1",
        "api": "openai-completions",
        "apiKey": "lokal",
        "models": [{
            "id": "qwen3.6-35b-a3b",
            "name": "Qwen3.6 35B A3B lokal",
            "reasoning": False,
            "input": ["text"],
            "contextWindow": 32768,
            "maxTokens": 4096,
            "cost": {"input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0},
            "compat": {"supportsDeveloperRole": False, "supportsStore": False,
                       "maxTokensField": "max_tokens"},
        }],
    },
    "lokal-gemma": {
        "name": "Gemma 4 E4B lokal (audio dan gambar)",
        "baseUrl": "http://127.0.0.1:8081/v1",
        "api": "openai-completions",
        "apiKey": "lokal",
        "models": [{
            "id": "gemma-4-e4b",
            "name": "Gemma 4 E4B lokal",
            "reasoning": False,
            "input": ["text", "image"],
            "contextWindow": 8192,
            "maxTokens": 4096,
            "cost": {"input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0},
            "compat": {"supportsDeveloperRole": False, "supportsStore": False,
                       "maxTokensField": "max_tokens"},
        }],
    },
}


def main():
    path = os.path.expanduser("~/.pi/agent/models.json")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = {}
    if os.path.exists(path):
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        shutil.copyfile(path, path + ".bak")
    if not isinstance(data, dict):
        print("models.json lama bukan objek JSON, berhenti biar tidak merusak.")
        return 1
    providers = data.setdefault("providers", {})
    if not isinstance(providers, dict):
        print("Kunci providers di models.json lama bukan objek, berhenti.")
        return 1
    lama = [k for k in providers if k not in BARU]
    providers.update(BARU)
    data.setdefault("$schema", "https://pi.dev/schemas/models.schema.json")
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.replace(tmp, path)
    print("Model lokal ditambahkan: lokal-qwen/qwen3.6-35b-a3b, lokal-gemma/gemma-4-e4b")
    print("Provider lama dipertahankan:", ", ".join(lama) if lama else "(tidak ada)")
    print("Backup file lama:", path + ".bak")
    return 0


if __name__ == "__main__":
    sys.exit(main())
