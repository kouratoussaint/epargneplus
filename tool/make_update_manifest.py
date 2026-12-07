#!/usr/bin/env python3
"""Génère update.json (manifeste de mise à jour intégrée) à partir des APK signés.

Usage : make_update_manifest.py --repo OWNER/REPO --tag v1.1.0 --version-name 1.1.0 --version-code 3 \
          --notes release-notes/1.1.0.md --out update.json EpargnePlus-1.1.0-arm64-v8a.apk ...
L'ABI est lue dans le nom du fichier (suffixe -arm64-v8a, -armeabi-v7a, -x86_64 ou -universal).
"""
import argparse
import datetime
import hashlib
import json
import os
import re
import sys

ABIS = ("arm64-v8a", "armeabi-v7a", "x86_64", "universal")


def notes_text(path):
    """Texte brut pour l'application : sans titres ni balises Markdown."""
    lines = []
    for raw in open(path, encoding="utf-8").read().splitlines():
        line = raw.strip()
        if not line or line.startswith("#"):
            continue
        line = re.sub(r"\*\*|`", "", line)
        line = re.sub(r"^[-*] ", "• ", line)
        lines.append(line)
    text = "\n".join(lines)
    return text[:1500]


def main():
    p = argparse.ArgumentParser()
    p.add_argument("--repo", required=True)
    p.add_argument("--tag", required=True)
    p.add_argument("--version-name", required=True)
    p.add_argument("--version-code", type=int, required=True)
    p.add_argument("--min-sdk", type=int, default=24)
    p.add_argument("--notes", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("apks", nargs="+")
    a = p.parse_args()
    if not re.fullmatch(r"\d{1,3}\.\d{1,3}\.\d{1,3}", a.version_name):
        sys.exit("Numéro de version invalide : " + a.version_name)
    entries = []
    for path in a.apks:
        name = os.path.basename(path)
        abi = next((x for x in ABIS if name.endswith("-" + x + ".apk")), None)
        if abi is None:
            sys.exit("ABI introuvable dans le nom : " + name)
        h = hashlib.sha256()
        with open(path, "rb") as f:
            for chunk in iter(lambda: f.read(1 << 20), b""):
                h.update(chunk)
        entries.append({
            "abi": abi,
            "url": f"https://github.com/{a.repo}/releases/download/{a.tag}/{name}",
            "size": os.path.getsize(path),
            "sha256": h.hexdigest(),
        })
    entries.sort(key=lambda e: ABIS.index(e["abi"]))
    manifest = {
        "schema": 1,
        "app": "com.fasosoft.epargneplus",
        "versionName": a.version_name,
        "versionCode": a.version_code,
        "minSdk": a.min_sdk,
        "publishedAt": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "notes": notes_text(a.notes),
        "apks": entries,
    }
    with open(a.out, "w", encoding="utf-8") as f:
        json.dump(manifest, f, ensure_ascii=False, indent=2)
    print(json.dumps(manifest, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
