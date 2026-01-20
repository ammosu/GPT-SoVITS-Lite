#!/bin/bash
# GPT-SoVITS Few-Shot Voice Clone - Model Download Script
# Usage: bash download_models.sh [--mirror]
#   --mirror: Use HuggingFace mirror (hf-mirror.com) for faster download in China

set -e

# Parse arguments
USE_MIRROR=false
for arg in "$@"; do
    case $arg in
        --mirror)
            USE_MIRROR=true
            shift
            ;;
    esac
done

# Set HuggingFace endpoint
if [ "$USE_MIRROR" = true ]; then
    export HF_ENDPOINT="https://hf-mirror.com"
    echo "Using HuggingFace mirror: $HF_ENDPOINT"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

echo "================================================"
echo "GPT-SoVITS Few-Shot Voice Clone - Model Download"
echo "================================================"
echo ""

# Create directories
mkdir -p GPT_SoVITS/pretrained_models
mkdir -p tools/asr/models

# ========================
# 1. Download Base Models
# ========================
echo ""
echo "[1/4] Downloading base pretrained models..."
echo "----------------------------------------------"

# Using huggingface-cli or modelscope
if command -v huggingface-cli &> /dev/null; then
    echo "Using huggingface-cli..."

    # GSV-v2 pretrained models
    huggingface-cli download lj1995/GPT-SoVITS \
        gsv-v2final-pretrained/s1bert25hz-5kh-longer-epoch=12-step=369668.ckpt \
        gsv-v2final-pretrained/s2G2333k.pth \
        gsv-v2final-pretrained/s2D2333k.pth \
        --local-dir GPT_SoVITS/pretrained_models \
        --local-dir-use-symlinks False
else
    echo "huggingface-cli not found, using wget..."

    mkdir -p GPT_SoVITS/pretrained_models/gsv-v2final-pretrained

    BASE_URL="https://huggingface.co/lj1995/GPT-SoVITS/resolve/main"
    if [ "$USE_MIRROR" = true ]; then
        BASE_URL="https://hf-mirror.com/lj1995/GPT-SoVITS/resolve/main"
    fi

    wget -c "$BASE_URL/gsv-v2final-pretrained/s1bert25hz-5kh-longer-epoch=12-step=369668.ckpt" \
        -O GPT_SoVITS/pretrained_models/gsv-v2final-pretrained/s1bert25hz-5kh-longer-epoch=12-step=369668.ckpt

    wget -c "$BASE_URL/gsv-v2final-pretrained/s2G2333k.pth" \
        -O GPT_SoVITS/pretrained_models/gsv-v2final-pretrained/s2G2333k.pth

    wget -c "$BASE_URL/gsv-v2final-pretrained/s2D2333k.pth" \
        -O GPT_SoVITS/pretrained_models/gsv-v2final-pretrained/s2D2333k.pth
fi

echo "Base models downloaded!"

# ========================
# 2. Download BERT Model
# ========================
echo ""
echo "[2/4] Downloading Chinese BERT model..."
echo "----------------------------------------------"

if [ ! -d "GPT_SoVITS/pretrained_models/chinese-roberta-wwm-ext-large" ]; then
    if command -v huggingface-cli &> /dev/null; then
        huggingface-cli download hfl/chinese-roberta-wwm-ext-large \
            --local-dir GPT_SoVITS/pretrained_models/chinese-roberta-wwm-ext-large \
            --local-dir-use-symlinks False
    else
        echo "Please manually download chinese-roberta-wwm-ext-large from:"
        echo "  https://huggingface.co/hfl/chinese-roberta-wwm-ext-large"
        echo "  Place in: GPT_SoVITS/pretrained_models/chinese-roberta-wwm-ext-large/"
    fi
else
    echo "BERT model already exists, skipping..."
fi

# ========================
# 3. Download HuBERT Model
# ========================
echo ""
echo "[3/4] Downloading Chinese HuBERT model..."
echo "----------------------------------------------"

if [ ! -d "GPT_SoVITS/pretrained_models/chinese-hubert-base" ]; then
    if command -v huggingface-cli &> /dev/null; then
        huggingface-cli download TencentGameMate/chinese-hubert-base \
            --local-dir GPT_SoVITS/pretrained_models/chinese-hubert-base \
            --local-dir-use-symlinks False
    else
        echo "Please manually download chinese-hubert-base from:"
        echo "  https://huggingface.co/TencentGameMate/chinese-hubert-base"
        echo "  Place in: GPT_SoVITS/pretrained_models/chinese-hubert-base/"
    fi
else
    echo "HuBERT model already exists, skipping..."
fi

# ========================
# 4. Download ASR Models
# ========================
echo ""
echo "[4/4] Downloading ASR models (FunASR)..."
echo "----------------------------------------------"

# FunASR models are downloaded automatically on first use via modelscope
# But we can pre-download them
python3 -c "
from modelscope import snapshot_download
import os

model_dir = 'tools/asr/models'
os.makedirs(model_dir, exist_ok=True)

print('Downloading speech_paraformer-large...')
snapshot_download('damo/speech_paraformer-large_asr_nat-zh-cn-16k-common-vocab8404-pytorch',
                  cache_dir=model_dir)

print('Downloading punc_ct-transformer...')
snapshot_download('damo/punc_ct-transformer_zh-cn-common-vocab272727-pytorch',
                  cache_dir=model_dir)

print('Downloading speech_fsmn_vad...')
snapshot_download('damo/speech_fsmn_vad_zh-cn-16k-common-pytorch',
                  cache_dir=model_dir)

print('ASR models downloaded!')
" 2>/dev/null || echo "ASR models will be downloaded on first use."

echo ""
echo "================================================"
echo "Download complete!"
echo "================================================"
echo ""
echo "Downloaded models:"
echo "  - GPT-SoVITS v2 pretrained (s1, s2G, s2D)"
echo "  - Chinese BERT (chinese-roberta-wwm-ext-large)"
echo "  - Chinese HuBERT (chinese-hubert-base)"
echo "  - FunASR models (speech recognition)"
echo ""
echo "You can now run voice cloning:"
echo "  python voice_clone.py -i video.mp4 -n my_voice"
echo ""
