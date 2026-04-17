ARG CUDA_VERSION=13.2.0
ARG UBUNTU_VERSION=24.04
FROM nvidia/cuda:${CUDA_VERSION}-devel-ubuntu${UBUNTU_VERSION}

RUN apt-get update && \
    apt-get install -y gcc-14 g++-14 build-essential cmake python3 python3-pip git libssl-dev libcurl4-openssl-dev curl && \
    rm -rf /var/lib/apt/lists/*

ENV CC=gcc-14 CXX=g++-14 CUDAHOSTCXX=g++-14

RUN git clone --depth 1 https://github.com/ggml-org/llama.cpp /app && \
    cd /app && \
    CMAKE_ARGS="-DCMAKE_CUDA_ARCHITECTURES=120" \
    cmake -B build -DGGML_NATIVE=OFF -DGGML_CUDA=ON -DGGML_BACKEND_DL=ON -DGGML_CPU_ALL_VARIANTS=ON -DLLAMA_BUILD_TESTS=OFF -DGGML_CUDA_FA_ALL_QUANTS=ON -DGGML_CUDA_F16=ON -DGGML_FLASH_ATTN=ON -DGGML_CCACHE=OFF . && \
    cmake --build build --config Release -j$(nproc)

WORKDIR /app

COPY ./models.ini /app/models.ini

ENV LLAMA_ARG_HOST=0.0.0.0

ENTRYPOINT ["/app/build/bin/llama-server"]
