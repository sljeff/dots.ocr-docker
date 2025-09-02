# DotsOCR OpenAI-compatible API

Ships with DotsOCR weights. Serves an OpenAI-compatible REST API via vLLM.

## Usage
```bash
docker run --gpus all --shm-size 4g -p 8000:8000 kindjeff/dots.ocr
```
Open http://localhost:8000/docs for the API UI.

## Environment Variables
Defaults target H200; tune as needed.
| Variable | Default | Description |
|---|---|---|
| TENSOR_PARALLEL_SIZE | 1 | Tensor-parallel shards (GPUs). |
| GPU_MEMORY_UTILIZATION | 0.93 | Fraction of GPU memory to use. |
| CHAT_TEMPLATE_CONTENT_FORMAT | string | Chat template content format. |
| SERVED_MODEL_NAME | model | Public model name (use in requests). |
| VLLM_HOST / HOST | 0.0.0.0 | Bind address. |
| VLLM_PORT / PORT | 8000 | Port. |
| MAX_NUM_SEQS | 128 | Max concurrent sequences. |
| MAX_MODEL_LEN | 32768 | Max context tokens. |
| MAX_NUM_BATCHED_TOKENS | 65536 | Max tokens per batch. |
| VLLM_API_KEY | empty | If set, require Authorization: Bearer <key>. |
