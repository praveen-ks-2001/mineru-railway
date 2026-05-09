#!/bin/sh
set -e

PORT="${PORT:-8000}"
mkdir -p "${HF_HOME:-/data/huggingface}"

if [ "${MINERU_DOWNLOAD_ON_BOOT:-1}" = "1" ] && [ ! -d "${HF_HOME}/hub/models--opendatalab--PDF-Extract-Kit-1.0" ] && [ ! -f "${HF_HOME}/.mineru-pipeline-models-downloaded" ]; then
    echo "[entrypoint] Downloading pipeline models from Hugging Face into ${HF_HOME} (one-time, ~1-2 GB)..."
    if mineru-models-download -s huggingface -m pipeline >/tmp/mineru-download.log 2>&1; then
        touch "${HF_HOME}/.mineru-pipeline-models-downloaded"
        echo "[entrypoint] Models downloaded."
    else
        echo "[entrypoint] WARNING: pre-download failed (will fall back to lazy download on first request):"
        tail -n 30 /tmp/mineru-download.log || true
    fi
fi

echo "[entrypoint] Starting mineru-api on 0.0.0.0:${PORT}"
exec mineru-api --host 0.0.0.0 --port "${PORT}"
