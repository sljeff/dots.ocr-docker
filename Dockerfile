# DotsOCR + vLLM server image
# Base: generic vLLM OpenAI API image
FROM rednotehilab/dots.ocr:vllm-openai-v0.9.1

# Work under /opt to keep things tidy
WORKDIR /opt

# Clone DotsOCR, install in editable mode, and download weights
# Note: this step will bake model weights into the image (large size)
RUN git clone https://github.com/rednote-hilab/dots.ocr.git \
    && cd dots.ocr \
    && python3 -m pip install -e . \
    && python3 tools/download_model.py

# Configure default model path (can be overridden at runtime)
ENV hf_model_path=/opt/dots.ocr/weights/DotsOCR

# Ensure vLLM CLI pre-imports DotsOCR modeling (matches your sed command)
RUN VLLM_BIN="$(which vllm)" \
    && sed -i \
       '/^from vllm\.entrypoints\.cli\.main import main$/a \\nfrom DotsOCR import modeling_dots_ocr_vllm' \
       "$VLLM_BIN"

# Expose API port
EXPOSE 8000

# Set baseline PYTHONPATH; original is empty so no need to concatenate
ENV PYTHONPATH=/opt/dots.ocr/weights

# Use a wrapper to support env-based overrides for vLLM args
COPY start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/start.sh
ENTRYPOINT ["/usr/local/bin/start.sh"]
