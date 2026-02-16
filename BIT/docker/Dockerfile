ARG CUDA_VERSION=13.1.0
FROM nvidia/cuda:${CUDA_VERSION}-devel-ubuntu22.04

ARG HF_TOKEN
ENV HF_HOME=/opt/.cache/huggingface \
    MODEL_HOME=/opt/models \
    PATH="/opt/llama.cpp/build/bin:${PATH}"
ARG OPENCLAW_USERNAME=openclaw
ARG OPENCLAW_PASSWORD=changeme
ENV OPENCLAW_USERNAME=${OPENCLAW_USERNAME}
ENV OPENCLAW_PASSWORD=${OPENCLAW_PASSWORD}

WORKDIR /opt

# Install required packages
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      git \
      build-essential cmake \
      python3 python3-pip python3-venv \
      curl ca-certificates gnupg \
      pkg-config \
      systemd systemd-sysv dbus sudo \
      libssl-dev && \
    rm -rf /var/lib/apt/lists/*


# Install NodeJS
ENV NODE_JS=node_22.x
RUN mkdir -p /etc/apt/keyrings
RUN curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg
RUN echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/${NODE_JS} nodistro main" | tee /etc/apt/sources.list.d/nodesource.list
RUN apt-get update && \
apt-get install -y nodejs
RUN node --version 
RUN npm --version


# Install Google Chrome
ENV CHROME_DEB_URL=https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
RUN wget -O /tmp/chrome.deb "$CHROME_DEB_URL" \
 && apt-get update \
 && apt-get install -y /tmp/chrome.deb \
 && rm -f /tmp/chrome.deb
RUN ln -s /usr/bin/google-chrome /usr/bin/chromium-browser    


# Install Huggingface & dependencies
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


# Create a non-root user for openClaw 
RUN useradd -m -d /home/$OPENCLAW_USERNAME -s /bin/bash "$OPENCLAW_USERNAME" && \
    echo "$OPENCLAW_USERNAME ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    mkdir -p /home/$OPENCLAW_USERNAME/.ssh && \
    chmod 700 /home/$OPENCLAW_USERNAME/.ssh && \
    # ensure ownership of the home directory and its contents
    chown -R $OPENCLAW_USERNAME:$OPENCLAW_USERNAME /home/$OPENCLAW_USERNAME && \
    # set the user's password from build arg / env var
    echo "$OPENCLAW_USERNAME:$OPENCLAW_PASSWORD" | chpasswd


EXPOSE 8080 8000

USER ${OPENCLAW_USERNAME}

# Install brew
RUN /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
RUN echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.bashrc
RUN eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
RUN ls -al /home/linuxbrew/
RUN ls -al /home/linuxbrew/.linuxbrew/
RUN ls -al /home/linuxbrew/.linuxbrew/bin/

USER root

ENTRYPOINT ["/bin/bash"]
CMD ["-c", "echo 'Specify run_llama.sh or run_vllm.sh as the container command.'"]
