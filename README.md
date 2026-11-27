# RunPod Qwen 27B Load Balancer Worker

RunPod Serverless load-balancing worker for Qwen3.8-27B-Uncensored GGUF.

- Main OpenAI-compatible server: llama.cpp on port 8000
- Health check: `GET /ping` on port 8081, returns 204 while loading and 200 when ready
- Model files are downloaded to `/runpod-volume/models` on first start if missing
- Expected endpoint settings: Load Balancer, Active workers 0, Max workers 1, Idle timeout 300
