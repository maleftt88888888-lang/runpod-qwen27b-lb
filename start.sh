#!/bin/sh
set -e

mkdir -p "$(dirname "$MODEL_PATH")"
[ -f "$MODEL_PATH" ] || [ ! -f /runpod-volume/llama-cache/Qwen3.8-27B-Uncensored-Q4_K_M.gguf ] || MODEL_PATH=/runpod-volume/llama-cache/Qwen3.8-27B-Uncensored-Q4_K_M.gguf
[ -f "$MMPROJ_PATH" ] || [ ! -f /runpod-volume/llama-cache/mmproj-Qwen3.8-27B-Uncensored-F16.gguf ] || MMPROJ_PATH=/runpod-volume/llama-cache/mmproj-Qwen3.8-27B-Uncensored-F16.gguf
[ -f "$MODEL_PATH" ] || curl -L --fail -o "$MODEL_PATH.tmp" https://huggingface.co/JonathanColetti/Qwen3.8-27B-Uncensored-GGUF/resolve/main/Qwen3.8-27B-Uncensored-Q4_K_M.gguf
[ -f "$MODEL_PATH" ] || mv "$MODEL_PATH.tmp" "$MODEL_PATH"
[ -f "$MMPROJ_PATH" ] || curl -L --fail -o "$MMPROJ_PATH.tmp" https://huggingface.co/JonathanColetti/Qwen3.8-27B-Uncensored-GGUF/resolve/main/mmproj-Qwen3.8-27B-Uncensored-F16.gguf
[ -f "$MMPROJ_PATH" ] || mv "$MMPROJ_PATH.tmp" "$MMPROJ_PATH"

python3 /lb_shim.py &

exec /app/llama-server \
  -m "$MODEL_PATH" \
  --mmproj "$MMPROJ_PATH" \
  --host 0.0.0.0 \
  --port "$LLAMA_PORT" \
  -c "$N_CTX" \
  --cache-type-k "$KV_CACHE_TYPE" \
  --cache-type-v "$KV_CACHE_TYPE" \
  --parallel "$PARALLEL" \
  --n-gpu-layers 99 \
  --jinja
