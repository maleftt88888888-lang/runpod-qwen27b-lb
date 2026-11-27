FROM ghcr.io/ggml-org/llama.cpp:server-cuda

RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 curl ca-certificates \
 && rm -rf /var/lib/apt/lists/*

COPY lb_shim.py /lb_shim.py
COPY start.sh /start.sh
RUN chmod +x /start.sh

ENV MODEL_PATH=/runpod-volume/models/Qwen3.8-27B-Uncensored-Q4_K_M.gguf \
    MMPROJ_PATH=/runpod-volume/models/mmproj-Qwen3.8-27B-Uncensored-F16.gguf \
    N_CTX=131072 \
    KV_CACHE_TYPE=q4_0 \
    PARALLEL=1 \
    PORT=8000 \
    LLAMA_PORT=8000 \
    PORT_HEALTH=8081 \
    HEALTH_CHECK_PATH=/ping

ENTRYPOINT []
CMD ["/start.sh"]
