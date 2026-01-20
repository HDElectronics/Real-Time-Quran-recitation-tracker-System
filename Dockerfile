# Use NVIDIA CUDA 11.8 base image with Ubuntu 22.04
FROM nvidia/cuda:11.8.0-cudnn8-devel-ubuntu22.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    CUDA_HOME=/usr/local/cuda-11.8 \
    PATH=/usr/local/cuda-11.8/bin:$PATH \
    LD_LIBRARY_PATH=/usr/local/cuda-11.8/lib64:$LD_LIBRARY_PATH

# Install system dependencies
RUN apt-get update && apt-get install -y \
    python3.10 \
    python3-pip \
    python3-dev \
    ffmpeg \
    libsndfile1 \
    git \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy requirements first for better layer caching
COPY requirements.txt .

# Upgrade pip to avoid dependency resolution issues
RUN pip install --no-cache-dir --upgrade pip setuptools wheel

# Install PyTorch with CUDA 11.8 support
RUN pip install --no-cache-dir torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118

# Install NeMo toolkit and other dependencies
RUN pip install --no-cache-dir nemo-toolkit[asr]>=1.20.0 && \
    pip install --no-cache-dir librosa>=0.10.0 soundfile>=0.12.0

# Install remaining Python dependencies
RUN pip install --no-cache-dir \
    Flask==3.1.1 \
    Flask-SocketIO==5.5.1 \
    flask-cors==6.0.1 \
    Flask-Compress==1.15 \
    python-dotenv==1.0.1 \
    groq==0.31.0 \
    ffmpeg-python==0.2.0 \
    python-Levenshtein==0.27.1 \
    gunicorn \
    eventlet==0.33.3

# Copy application code
COPY . .

# Create directory for ASR model if not exists
RUN mkdir -p arabic-asr

# Expose the application port
EXPOSE 7860

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:7860/ || exit 1

# Set the entrypoint
CMD ["python3", "run.py"]
