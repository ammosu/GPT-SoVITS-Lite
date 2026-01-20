#!/bin/bash
# GPT-SoVITS Few-Shot Voice Clone - Installation Script
# Usage: bash install.sh [--cuda <version>] [--mirror]
#
# Options:
#   --cuda <version>  : CUDA version (12.1, 12.4, cpu), default: auto-detect
#   --mirror          : Use PyPI mirror for faster download in China

set -e

# Parse arguments
CUDA_VERSION=""
USE_MIRROR=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --cuda)
            CUDA_VERSION="$2"
            shift 2
            ;;
        --mirror)
            USE_MIRROR=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "================================================"
echo "GPT-SoVITS Few-Shot Voice Clone - Installation"
echo "================================================"
echo ""

# Check Python version
PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}' | cut -d. -f1,2)
echo "Python version: $PYTHON_VERSION"

if [[ "$PYTHON_VERSION" != "3.10" && "$PYTHON_VERSION" != "3.11" ]]; then
    echo "Warning: Python 3.10 or 3.11 is recommended"
fi

# Auto-detect CUDA if not specified
if [ -z "$CUDA_VERSION" ]; then
    if command -v nvcc &> /dev/null; then
        CUDA_VERSION=$(nvcc --version | grep "release" | sed -n 's/.*release \([0-9]*\.[0-9]*\).*/\1/p')
        echo "Detected CUDA version: $CUDA_VERSION"
    elif command -v nvidia-smi &> /dev/null; then
        CUDA_VERSION=$(nvidia-smi | grep "CUDA Version" | sed -n 's/.*CUDA Version: \([0-9]*\.[0-9]*\).*/\1/p')
        echo "Detected CUDA version from nvidia-smi: $CUDA_VERSION"
    else
        CUDA_VERSION="cpu"
        echo "No CUDA detected, using CPU"
    fi
fi

# Create virtual environment
echo ""
echo "[1/4] Creating virtual environment..."
echo "----------------------------------------------"

if [ -d ".venv" ]; then
    echo "Virtual environment already exists"
else
    python3 -m venv .venv
    echo "Virtual environment created"
fi

source .venv/bin/activate

# Upgrade pip
pip install --upgrade pip

# Set PyPI mirror if requested
if [ "$USE_MIRROR" = true ]; then
    echo "Using PyPI mirror: https://pypi.tuna.tsinghua.edu.cn/simple"
    PIP_EXTRA="-i https://pypi.tuna.tsinghua.edu.cn/simple"
else
    PIP_EXTRA=""
fi

# Install PyTorch
echo ""
echo "[2/4] Installing PyTorch (CUDA: $CUDA_VERSION)..."
echo "----------------------------------------------"

case $CUDA_VERSION in
    12.1)
        pip install torch torchaudio --index-url https://download.pytorch.org/whl/cu121
        ;;
    12.4)
        pip install torch torchaudio --index-url https://download.pytorch.org/whl/cu124
        ;;
    cpu)
        pip install torch torchaudio --index-url https://download.pytorch.org/whl/cpu
        ;;
    *)
        echo "Using default PyTorch installation"
        pip install torch torchaudio
        ;;
esac

# Install requirements
echo ""
echo "[3/4] Installing dependencies..."
echo "----------------------------------------------"

pip install $PIP_EXTRA -r requirements.txt

# Install FFmpeg check
echo ""
echo "[4/4] Checking FFmpeg..."
echo "----------------------------------------------"

if command -v ffmpeg &> /dev/null; then
    FFMPEG_VERSION=$(ffmpeg -version | head -n1)
    echo "FFmpeg found: $FFMPEG_VERSION"
else
    echo "FFmpeg not found!"
    echo "Please install FFmpeg:"
    echo "  Ubuntu/Debian: sudo apt install ffmpeg"
    echo "  macOS: brew install ffmpeg"
    echo "  Windows: Download from https://ffmpeg.org/download.html"
fi

echo ""
echo "================================================"
echo "Installation complete!"
echo "================================================"
echo ""
echo "Next steps:"
echo "  1. Download pretrained models:"
echo "     bash download_models.sh"
echo ""
echo "  2. Run voice cloning:"
echo "     source .venv/bin/activate"
echo "     python voice_clone.py -i video.mp4 -n my_voice"
echo ""
