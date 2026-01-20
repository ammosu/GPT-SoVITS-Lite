# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

GPT-SoVITS Few-Shot Voice Clone - A streamlined implementation of GPT-SoVITS for few-shot voice cloning. Train a voice model from just 3-10 minutes of audio for text-to-speech synthesis.

**Tech stack:** Python 3.10/3.11, PyTorch 2.1+, PyTorch Lightning, FunASR, FFmpeg

**Multi-language support:** Chinese (zh), English (en), Japanese (ja), Korean (ko), Cantonese (yue)

## Common Commands

**Important**: Always use the virtual environment Python:
```bash
# If not activated, either activate or use full path:
source .venv/bin/activate
# Or use directly:
.venv/bin/python script.py
```

```bash
# Installation (using uv - recommended)
uv venv .venv --python 3.11
source .venv/bin/activate
uv pip install torch torchaudio --index-url https://download.pytorch.org/whl/cu121
uv pip install -r requirements.txt
bash download_models.sh                      # Download pretrained models

# Installation (traditional venv)
bash install.sh                              # Auto-detect CUDA version
bash install.sh --cuda 12.4                  # Specify CUDA version
bash download_models.sh                      # Download pretrained models

# Voice cloning (main workflow)
python voice_clone.py -i video.mp4 -n speaker_name           # Basic (6 min training data)
python voice_clone.py -i input.mp4 -n name -d 10 --test      # 10 min data, auto-test after

# TTS inference with trained models
python tts_inference.py \
    --gpt GPT_weights/name-e15.ckpt \
    --sovits SoVITS_weights_v2/name_e8_s96.pth \
    --ref output/name/ref_audio.wav \
    --text "Text to synthesize" \
    --output output.wav

# Manual data processing (alternative to voice_clone.py)
python GPT_SoVITS/prepare_datasets/1-get-text.py
python GPT_SoVITS/prepare_datasets/2-get-hubert-wav32k.py
python GPT_SoVITS/prepare_datasets/3-get-semantic.py

# Training (called by voice_clone.py, rarely run directly)
python GPT_SoVITS/s1_train.py --config_file config.yaml   # GPT training
python GPT_SoVITS/s2_train.py --config config.json        # SoVITS training
```

## Architecture

### Pipeline Flow

```
Audio Input (MP4/WAV/MP3)
    ↓
[voice_clone.py] - orchestrates the entire pipeline
    ├── Audio extraction (FFmpeg)
    ├── Audio slicing (tools/slicer2.py)
    ├── ASR recognition (tools/asr/funasr_asr.py)
    ├── Feature extraction (HuBERT, BERT)
    ├── GPT training (GPT_SoVITS/s1_train.py) → text→semantic tokens
    └── SoVITS training (GPT_SoVITS/s2_train.py) → semantic→audio
    ↓
Trained Models + Reference Audio (3-10 seconds)
    ↓
[tts_inference.py / GPT_SoVITS/TTS_infer_pack/TTS.py]
    ↓
Synthesized Audio
```

### Key Directories

- **GPT_SoVITS/AR/** - AutoRegressive (GPT-like) model for text-to-semantic token conversion
- **GPT_SoVITS/module/** - SoVITS models for semantic-to-audio conversion
- **GPT_SoVITS/TTS_infer_pack/** - Inference pipeline (TTS.py is the main engine)
- **GPT_SoVITS/text/** - Multi-language text processing, phonemizers, normalizers
- **GPT_SoVITS/prepare_datasets/** - Data preprocessing scripts (numbered 1-3)
- **tools/asr/** - FunASR integration for speech recognition
- **tools/slicer2.py** - Audio segmentation with silence detection
- **tools/audio_sr.py** & **tools/AP_BWE_main/** - Audio super-resolution (from original GPT-SoVITS)
- **GPT_SoVITS/sv.py** & **GPT_SoVITS/eres2net/** - Speaker verification (from original GPT-SoVITS)

### Key Entry Points

| File | Purpose |
|------|---------|
| `voice_clone.py` | Main automated pipeline (input→trained model) |
| `tts_inference.py` | CLI inference with trained models |
| `config.py` | Model paths, device detection, version configs |
| `GPT_SoVITS/s1_train.py` | Stage 1: GPT model training |
| `GPT_SoVITS/s2_train.py` | Stage 2: SoVITS model training |
| `GPT_SoVITS/TTS_infer_pack/TTS.py` | Core TTS inference engine |

### Output Structure

```
GPT_weights/{name}-e{epochs}.ckpt          # GPT model
SoVITS_weights_v2/{name}_e{epochs}_s*.pth  # SoVITS model
output/{name}/ref_audio.wav                # Reference audio (3-10 sec, auto-selected)
output/{name}/sliced/                      # Sliced audio segments
output/{name}/sliced.list                  # ASR transcription results
logs/{name}/                               # Features and training logs
```

## Important Notes

### Reference Audio Constraints
- **TTS inference requires reference audio between 3-10 seconds**
- `voice_clone.py` automatically selects a suitable clip from `output/{name}/sliced/`
- Priority: clips closest to 6 seconds → clips 3-10s → extract 6s from longer clips
- If auto-selected ref audio is unsuitable, manually choose from `output/{name}/sliced/`

### Training Parameters
- Minimum training data: 3 minutes; recommended: 6-10 minutes
- Default `batch_size=4` (for 8GB VRAM); reduce to 2 for 4GB VRAM
- Uses v2 model version (stable, good quality)
- Audio slicing uses `alpha=0` to avoid noise artifacts

### Audio Slicing Quality
- **Ideal slice length: 3-15 seconds** - shorter segments train more stably
- Very long segments (>30s) may reduce training quality
- `voice_clone.py` now includes automatic long segment splitting:
  - Silence threshold: `-40dB` (more sensitive than original `-34dB`)
  - Max segment length: `15 seconds` (longer segments are auto-split)
  - Reference audio selected from **middle segment** (avoids intro noise)
- Check slice lengths: `.venv/bin/python -c "import librosa,os; [print(f'{f}: {librosa.get_duration(path=f\"output/{name}/sliced/{f}\"):.1f}s') for f in sorted(os.listdir('output/{name}/sliced'))]"`

### CUDA Memory Management
```bash
# Set before running if encountering OOM
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True
```

## Common Issues & Fixes

### 1. CUDA OOM (Out of Memory)
Reduce `batch_size` in `voice_clone.py` (search for `"batch_size":`):
- 4GB VRAM: `batch_size=2`
- 8GB VRAM: `batch_size=4` (default)
- 16GB+ VRAM: `batch_size=8`

### 2. Reference Audio Length Error
Error: `參考音頻在3~10秒範圍外`

Solution: Extract 6 seconds from a middle segment:
```bash
# Find middle segment
.venv/bin/python -c "
import os
files = sorted(os.listdir('output/{name}/sliced'))
mid = files[len(files)//2]
print(f'Middle segment: {mid}')
"

# Extract 6 seconds from middle segment
ffmpeg -y -i "output/{name}/sliced/{middle_segment}.wav" -ss 2 -t 6 "output/{name}/ref_audio.wav"
```

### 3. Long Segments Causing Poor Training Quality
Problem: Audio with few pauses produces very long segments (>30s).

Solution: Already handled by `voice_clone.py`:
- Silence threshold lowered to `-40dB` (more sensitive)
- Segments longer than `15 seconds` are auto-split
- Reference audio taken from **middle segment** (not first)

### 4. Module Import Errors
If you encounter `ModuleNotFoundError`, ensure:
- PYTHONPATH includes project root (already handled in `voice_clone.py` and `tts_inference.py`)
- For `tools.audio_sr` or `GPT_SoVITS.sv` errors, copy from original GPT-SoVITS

### 5. Empty Training Data (ZeroDivisionError)
If `logs/{name}/2-name2text.txt` is empty, ASR failed. Check:
- `onnxruntime` is installed (`uv pip install onnxruntime`)
- Input audio has clear speech
- Re-run preprocessing after fixing

### 6. BigVGAN Import Error
Error: `ModuleNotFoundError: No module named 'BigVGAN'`

Already fixed in `GPT_SoVITS/TTS_infer_pack/TTS.py`: changed `from BigVGAN.bigvgan` to `from bigvgan`

## Files from Original GPT-SoVITS

These files are copied from the full [GPT-SoVITS](https://github.com/RVC-Boss/GPT-SoVITS) project:
- `tools/audio_sr.py` and `tools/AP_BWE_main/` - Audio super-resolution
- `GPT_SoVITS/sv.py` and `GPT_SoVITS/eres2net/` - Speaker verification

If these files are missing, copy from the original project:
```bash
# Assuming original GPT-SoVITS is at /path/to/GPT-SoVITS
cp /path/to/GPT-SoVITS/tools/audio_sr.py tools/
cp -r /path/to/GPT-SoVITS/tools/AP_BWE_main tools/
cp /path/to/GPT-SoVITS/GPT_SoVITS/sv.py GPT_SoVITS/
cp -r /path/to/GPT-SoVITS/GPT_SoVITS/eres2net GPT_SoVITS/
```

## Code Modifications Made

Key modifications from original GPT-SoVITS for this streamlined version:

1. **tools/slice_audio.py** - Added project root to sys.path for imports
2. **tools/my_utils.py** - Made gradio/pandas imports lazy (not in requirements)
3. **voice_clone.py** - Major modifications:
   - Added PYTHONPATH setup for subprocess calls
   - Added CUDA memory config (`PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True`)
   - Changed silence threshold from `-34dB` to `-40dB` (more sensitive)
   - Added `split_long_segments()` function to auto-split segments >15 seconds
   - Reference audio now selected from **middle segment** instead of first
   - Added `numpy` import for segment splitting calculations
4. **tts_inference.py** - Added PYTHONPATH setup at script start
5. **GPT_SoVITS/TTS_infer_pack/TTS.py** - Changed `from BigVGAN.bigvgan` to `from bigvgan` (pip package name)
