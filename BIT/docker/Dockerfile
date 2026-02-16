ARG CUDA_VERSION=12.8.0
FROM nvidia/cuda:${CUDA_VERSION}-devel-ubuntu22.04

ARG HF_TOKEN
ENV HF_HOME=/opt/.cache/huggingface \
    MODEL_HOME=/opt/models \
    PATH="/opt/llama.cpp/build/bin:${PATH}"

WORKDIR /opt

ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      git \
      build-essential \
      cmake \
      python3 \
      python3-pip \
      python3-venv \
      curl \
      ca-certificates \
      pkg-config \
      libssl-dev && \
    rm -rf /var/lib/apt/lists/*

RUN pip3 install --upgrade pip setuptools && \
    pip3 install \
      huggingface_hub==0.20.3 \
      transformers==4.45.2 \
      accelerate==0.24.1 \
      sentencepiece==0.1.99 \
      bitsandbytes==0.43.1 \
      protobuf==4.25.3 \
      numpy==1.26.4 \
      vllm==0.5.3 \
      uvicorn==0.30.1

# Build llama.cpp with CUDA support
RUN git clone --depth 1 https://github.com/ggerganov/llama.cpp.git && \
    cmake -S llama.cpp -B llama.cpp/build -DLLAMA_CUDA=ON && \
    cmake --build llama.cpp/build --config Release -j$(nproc)

# Runtime directory structure
RUN mkdir -p ${MODEL_HOME} /opt/runtime /opt/scripts

COPY docker/scripts /opt/scripts
RUN chmod +x /opt/scripts/*.sh

# Download and prepare models during build
RUN bash /opt/scripts/download_models.sh "${HF_TOKEN}" && rm -f /opt/scripts/.hf_download_tmp

COPY docker/runtime /opt/runtime
RUN chmod +x /opt/runtime/*.sh

EXPOSE 8080 8000

ENTRYPOINT ["/bin/bash"]
CMD ["-c", "echo 'Specify run_llama.sh or run_vllm.sh as the container command.'"]
