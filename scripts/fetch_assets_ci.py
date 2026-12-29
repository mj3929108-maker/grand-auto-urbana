#!/usr/bin/env python3
"""Streams large .glb/.gltf assets listed in assets_manifest.json directly inside GitHub Actions CI.
Enforces >= 50KB integrity floor, glTF magic header, retries, and writes assets/models_index.json."""
import json
import os
import shutil
import time
import urllib.request
from pathlib import Path

MANIFEST_CANDIDATES = [Path("assets_manifest.json"), Path("assets/ASSET_MANIFEST.json")]
TOKEN = os.environ.get("SKETCHFAB_API_TOKEN", "").strip()
ROOT = Path(".").resolve()
MODELS_DIR = ROOT / "assets" / "models"
MIN_GLB_BYTES = 50 * 1024

def is_safe_asset_path(res_path: str) -> Path | None:
    if not isinstance(res_path, str) or not res_path.startswith("res://assets/"):
        return None
    rel = res_path.replace("res://", "").replace("\\", "/")
    if ".." in rel or rel.startswith("/"):
        return None
    out = (ROOT / rel).resolve()
    if not str(out).startswith(str(ROOT) + os.sep):
        return None
    return out

def stream_download(url: str, dest: Path, headers: dict | None = None) -> bool:
    if not isinstance(url, str) or not url.startswith("https://"):
        return False
    tmp = dest.with_suffix(dest.suffix + ".part")
    min_size = MIN_GLB_BYTES if dest.suffix.lower() == ".glb" else 1024
    for attempt in range(2):
        try:
            req = urllib.request.Request(url, headers=headers or {"User-Agent": "OmniGame-Godot4-CI/1.0"})
            with urllib.request.urlopen(req, timeout=240) as resp, open(tmp, "wb") as f:
                shutil.copyfileobj(resp, f, length=1024 * 1024)
            sz = tmp.stat().st_size
            if sz < min_size:
                print(f"[REJECT tiny] {dest.name} ({sz} bytes < {min_size} bytes)")
                tmp.unlink(missing_ok=True)
                return False
            if dest.suffix.lower() == ".glb":
                with open(tmp, "rb") as f:
                    if f.read(4) != b"glTF":
                        print(f"[REJECT header] {dest.name} is not a valid glTF binary")
                        tmp.unlink(missing_ok=True)
                        return False
            tmp.replace(dest)
            return True
        except Exception as exc:
            print(f"Download attempt {attempt + 1} error for {dest}: {exc}")
            tmp.unlink(missing_ok=True)
            time.sleep(1.5)
    return False

def main() -> None:
    MODELS_DIR.mkdir(parents=True, exist_ok=True)
    manifest = next((p for p in MANIFEST_CANDIDATES if p.exists()), None)
    if not manifest:
        print("assets_manifest.json not found; skipping remote GLB download.")
        return

    data = json.loads(manifest.read_text(encoding="utf-8", errors="ignore"))
    assets = data.get("assets", [])
    print(f"Reading {len(assets)} assets from {manifest}...")
    sf_headers = {"Authorization": f"Token {TOKEN}", "User-Agent": "OmniGame-Godot4-CI/1.0"} if TOKEN else {}

    downloaded = 0
    verified_models = []
    total_bytes = 0
    for item in assets:
        raw_res = item.get("targetResPath") or item.get("path") or item.get("localPath") or ""
        if isinstance(raw_res, str) and raw_res.startswith("assets/"):
            raw_res = "res://" + raw_res
        dest = is_safe_asset_path(raw_res)
        if not dest:
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        if dest.exists() and dest.stat().st_size >= MIN_GLB_BYTES:
            sz = dest.stat().st_size
            total_bytes += sz
            verified_models.append({"resPath": item.get("targetResPath"), "name": dest.name, "sizeBytes": sz})
            continue

        # 1. Prefer direct HTTPS downloadUrl (zero token needed, fast CI streaming)
        direct_url = item.get("downloadUrl") or item.get("url") or ""
        if isinstance(direct_url, str) and direct_url.startswith("https://"):
            if stream_download(direct_url, dest):
                sz = dest.stat().st_size
                downloaded += 1
                total_bytes += sz
                verified_models.append({"resPath": item.get("targetResPath"), "name": dest.name, "sizeBytes": sz})
                print(f"[OK direct] {dest.name} ({sz / (1024 * 1024):.2f} MB)")
                continue

        # 2. Fallback to Sketchfab API v3 using UID + fallbackUids when secret token is available
        if item.get("source") == "sketchfab" and TOKEN:
            candidates = [item.get("uid")] + list(item.get("fallbackUids") or [])
            for uid in [u for u in candidates if isinstance(u, str) and len(u) >= 16][:3]:
                meta_url = f"https://api.sketchfab.com/v3/models/{uid}/download"
                try:
                    req = urllib.request.Request(meta_url, headers=sf_headers)
                    with urllib.request.urlopen(req, timeout=30) as resp:
                        payload = json.loads(resp.read().decode("utf-8"))
                    glb_url = (payload.get("glb") or {}).get("url")
                    if glb_url and stream_download(glb_url, dest):
                        sz = dest.stat().st_size
                        downloaded += 1
                        total_bytes += sz
                        verified_models.append({"resPath": item.get("targetResPath"), "name": dest.name, "sizeBytes": sz})
                        print(f"[OK sketchfab] {dest.name} ({sz / (1024 * 1024):.2f} MB)")
                        break
                except Exception as exc:
                    print(f"[SKIP] {uid}: {exc}")

    (MODELS_DIR.parent / "models_index.json").write_text(
        json.dumps({"totalModels": len(verified_models), "totalBytes": total_bytes, "models": verified_models}, indent=2),
        encoding="utf-8",
    )
    print(f"Asset streaming complete: {downloaded} downloaded, {len(verified_models)} verified ({total_bytes / (1024 * 1024):.2f} MB total).")
    if len(verified_models) == 0:
        print("WARNING: No .glb models were verified. Check assets_manifest.json or SKETCHFAB_API_TOKEN secret.")

if __name__ == "__main__":
    main()
