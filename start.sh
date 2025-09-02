#!/usr/bin/env bash
set -euo pipefail

# Merge DotsOCR weights dir into PYTHONPATH at runtime, preserving any existing value
export PYTHONPATH="/opt/dots.ocr/weights${PYTHONPATH:+:$PYTHONPATH}"

# Resolve model path (fixed to built-in weights)
MODEL_PATH="/opt/dots.ocr/weights/DotsOCR"

# Read overrides from environment (fallback to sane defaults)
TP_SIZE="${TENSOR_PARALLEL_SIZE:-1}"
GPU_MEM_UTIL="${GPU_MEMORY_UTILIZATION:-0.93}"
CHAT_FMT="${CHAT_TEMPLATE_CONTENT_FORMAT:-string}"
SERVED_NAME="${SERVED_MODEL_NAME:-model}"
HOST_ADDR="${VLLM_HOST:-${HOST:-0.0.0.0}}"
PORT_NUM="${VLLM_PORT:-${PORT:-8000}}"
MAX_NUM_SEQS="${MAX_NUM_SEQS:-128}"
MAX_MODEL_LEN="${MAX_MODEL_LEN:-32768}"
MAX_NUM_BATCHED_TOKENS="${MAX_NUM_BATCHED_TOKENS:-65536}"
# Optional API key; if set, requests must include Authorization: Bearer <key>
API_KEY="${VLLM_API_KEY:-}"

is_true() {
  case "$1" in
    1|true|TRUE|True|yes|YES|y|Y) return 0 ;;
    *) return 1 ;;
  esac
}

args=(
  "$MODEL_PATH"
  "--tensor-parallel-size" "$TP_SIZE"
  "--gpu-memory-utilization" "$GPU_MEM_UTIL"
  "--chat-template-content-format" "$CHAT_FMT"
  "--served-model-name" "$SERVED_NAME"
  "--host" "$HOST_ADDR"
  "--port" "$PORT_NUM"
  "--max-num-seqs" "$MAX_NUM_SEQS"
  "--max-model-len" "$MAX_MODEL_LEN"
  "--max-num-batched-tokens" "$MAX_NUM_BATCHED_TOKENS"
)

# Always trust remote code (required by model)
args+=("--trust-remote-code")

# Enable API key auth if provided
if [[ -n "$API_KEY" ]]; then
  args+=("--api-key" "$API_KEY")
fi

# Allow callers to append/override by adding extra CLI args
exec vllm serve "${args[@]}" "$@"
