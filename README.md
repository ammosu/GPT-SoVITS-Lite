# GPT-SoVITS Few-Shot Voice Clone

這是 [GPT-SoVITS](https://github.com/RVC-Boss/GPT-SoVITS) 的精簡版本，專注於 **Few-Shot 語音克隆**功能。

只需 **6 分鐘** 的訓練音頻，即可克隆任何人的聲音！

## 功能特點

- **Few-Shot 語音克隆**: 只需 3-10 分鐘的訓練資料
- **全自動化流程**: 從影片到訓練完成，一個指令搞定
- **中文優化**: 使用 FunASR 進行高品質中文語音識別
- **多語言支援**: 支援中文、英文、日文、韓文、粵語

## 系統需求

### 硬體需求
- **GPU**: NVIDIA GPU，至少 4GB VRAM（推薦 8GB+）
- **RAM**: 至少 16GB
- **硬碟**: 約 10GB（包含預訓練模型）

### 軟體需求
- **Python**: 3.10 或 3.11（推薦 3.11）
- **CUDA**: 12.1 或 12.4（推薦）
- **FFmpeg**: 音頻處理必須

### 測試環境
| Python | PyTorch | CUDA | 狀態 |
|--------|---------|------|------|
| 3.11 | 2.5.1 | 12.1 | ✅ |
| 3.10 | 2.5.1 | 12.4 | ✅ |
| 3.10 | 2.1.0 | 12.1 | ✅ |

## 快速開始

### 1. 安裝

#### 使用 uv（推薦，速度更快）

```bash
# 克隆專案
git clone https://github.com/your-repo/GPT-SoVITS-FewShot.git
cd GPT-SoVITS-FewShot

# 建立虛擬環境
uv venv .venv --python 3.11
source .venv/bin/activate

# 安裝 PyTorch（CUDA 12.1）
uv pip install torch torchaudio --index-url https://download.pytorch.org/whl/cu121

# 安裝其他依賴
uv pip install -r requirements.txt
```

#### 使用傳統 venv

```bash
# 克隆專案
git clone https://github.com/your-repo/GPT-SoVITS-FewShot.git
cd GPT-SoVITS-FewShot

# 使用安裝腳本
bash install.sh

# 或手動安裝
python -m venv .venv
source .venv/bin/activate
pip install torch torchaudio --index-url https://download.pytorch.org/whl/cu121
pip install -r requirements.txt
```

### 2. 下載預訓練模型

```bash
bash download_models.sh

# 中國用戶使用鏡像加速
bash download_models.sh --mirror
```

### 3. 執行語音克隆

```bash
source .venv/bin/activate

# 基本用法（6 分鐘訓練資料）
python voice_clone.py -i video.mp4 -n my_voice

# 指定訓練時長（10 分鐘）
python voice_clone.py -i video.mp4 -n my_voice -d 10

# 訓練完成後自動測試
python voice_clone.py -i video.mp4 -n my_voice --test
```

### 4. 使用訓練好的模型進行推理

```bash
python tts_inference.py \
    --gpt GPT_weights/my_voice-e15.ckpt \
    --sovits SoVITS_weights_v2/my_voice_e8_s160.pth \
    --ref output/my_voice/ref_audio.wav \
    --text "你好，這是語音合成測試。" \
    --output output.wav
```

**重要**: 參考音頻 (`--ref`) 必須是 **3-10 秒** 的音頻檔案，否則會報錯！

## 使用流程

### 自動化流程（推薦）

```bash
python voice_clone.py -i <輸入檔案> -n <說話者名稱> [選項]
```

#### 參數說明

| 參數 | 說明 | 預設值 |
|------|------|--------|
| `-i, --input` | 輸入檔案（MP4/WAV/MP3）| 必填 |
| `-n, --name` | 說話者名稱 | 必填 |
| `-d, --duration` | 訓練資料長度（分鐘）| 6 |
| `-v, --volume` | 音量增益倍數 | 3.0 |
| `--epochs-gpt` | GPT 訓練輪數 | 15 |
| `--epochs-sovits` | SoVITS 訓練輪數 | 8 |
| `--skip-train` | 只做預處理，跳過訓練 | False |
| `--test` | 訓練後自動測試 TTS | False |
| `--language` | 語言（zh/en/ja/ko/yue）| zh |

### TTS 推理參數

```bash
python tts_inference.py [選項]
```

| 參數 | 說明 | 預設值 |
|------|------|--------|
| `--gpt` | GPT 模型權重路徑 | 必填 |
| `--sovits` | SoVITS 模型權重路徑 | 必填 |
| `--ref` | 參考音頻路徑（**必須 3-10 秒**）| 必填 |
| `--text` | 要合成的文字 | 必填 |
| `--output, -o` | 輸出音頻路徑 | output.wav |
| `--lang` | 文字語言 | zh |
| `--speed` | 語速 (0.5-2.0) | 1.0 |
| `--top-k` | 採樣 top-k | 15 |
| `--top-p` | 採樣 top-p | 1.0 |
| `--temperature` | 溫度 | 1.0 |

## 輸出結構

訓練完成後，會產生以下檔案：

```
GPT-SoVITS-FewShot/
├── output/{name}/
│   ├── {name}_raw.wav      # 原始音頻（已調整音量）
│   ├── sliced/             # 切片後的音頻
│   ├── sliced.list         # ASR 識別結果
│   ├── {name}.list         # 訓練清單
│   └── ref_audio.wav       # 參考音頻（3-10秒）
│
├── logs/{name}/
│   ├── 2-name2text.txt     # 音素標註
│   ├── 3-bert/             # BERT 特徵
│   ├── 4-cnhubert/         # HuBERT 特徵
│   ├── 5-wav32k/           # 32kHz 音頻
│   ├── 6-name2semantic.tsv # 語義 token
│   ├── logs_s1_v2/         # GPT 訓練日誌
│   └── logs_s2_v2/         # SoVITS 訓練日誌
│
├── GPT_weights/
│   └── {name}-e15.ckpt     # GPT 模型權重
│
└── SoVITS_weights_v2/
    └── {name}_e8_s*.pth    # SoVITS 模型權重
```

## 使用訓練好的模型

### Python API

```python
import soundfile as sf
from GPT_SoVITS.TTS_infer_pack.TTS import TTS, TTS_Config

# 初始化
config = TTS_Config()
config.version = "v2"
tts = TTS(config)

# 載入訓練好的模型
tts.init_t2s_weights("GPT_weights/my_voice-e15.ckpt")
tts.init_vits_weights("SoVITS_weights_v2/my_voice_e8_s96.pth")

# TTS 合成
inputs = {
    "text": "你好，這是語音合成測試。",
    "text_lang": "zh",
    "ref_audio_path": "output/my_voice/ref_audio.wav",  # 必須 3-10 秒！
    "prompt_text": "",  # 可選：參考音頻的文字
    "prompt_lang": "zh",
    "top_k": 15,
    "top_p": 1.0,
    "temperature": 1.0,
    "text_split_method": "cut5",
    "speed_factor": 1.0,
}

result = tts.run(inputs)
for sr, audio in result:
    sf.write("output.wav", audio, sr)
```

### 參數調整

| 參數 | 說明 | 建議值 |
|------|------|--------|
| `top_k` | 採樣時考慮的 token 數量 | 5-20 |
| `top_p` | 核心採樣機率 | 0.8-1.0 |
| `temperature` | 溫度，影響多樣性 | 0.8-1.2 |
| `speed_factor` | 語速調整 | 0.8-1.2 |
| `text_split_method` | 切分方式 | cut0-cut5 |

## 常見問題與解決方案

### 1. 參考音頻長度錯誤

**錯誤訊息**: `參考音頻在3~10秒範圍外，請更換！`

**解決方案**: TTS 推理時，參考音頻必須在 **3-10 秒** 之間。從 `output/{name}/sliced/` 目錄選擇一個合適長度的音頻檔案：

```bash
# 查看切片音頻的長度
.venv/bin/python -c "
import librosa
import os
for f in sorted(os.listdir('output/{name}/sliced'))[:10]:
    y, sr = librosa.load(f'output/{name}/sliced/{f}', sr=None)
    print(f'{f}: {len(y)/sr:.2f}s')
"

# 從中間片段截取 6 秒作為參考音頻（避免使用開頭可能有雜音的片段）
ffmpeg -y -i "output/{name}/sliced/中間片段.wav" -ss 2 -t 6 "output/{name}/ref_audio.wav"
```

### 2. 切片過長導致訓練效果不佳

**問題**: 如果輸入音頻停頓較少，切片可能產生很長的片段（>30秒），影響訓練效果。

**解決方案**: `voice_clone.py` 已內建自動切分功能：
- 靜音檢測閾值: `-40dB`（較敏感）
- 最大片段長度: `15秒`（超過會自動均勻切分）
- 參考音頻自動從**中間片段**截取（避免開頭雜音）

如需手動調整，可修改 `voice_clone.py` 中的參數：
```python
# slice_audio 函數參數
threshold=-40,        # 靜音閾值 (dB)，越小越敏感
max_length_sec=15.0   # 最大片段長度，超過會被切分
```

### 3. GPU 記憶體不足 (CUDA OOM)

**錯誤訊息**: `torch.OutOfMemoryError: CUDA out of memory`

**解決方案**: 修改 `voice_clone.py` 中的 `batch_size`（預設為 4）：

```python
# 在 voice_clone.py 中搜尋 "batch_size"
# 4GB VRAM: batch_size=2
# 8GB VRAM: batch_size=4
# 16GB+ VRAM: batch_size=8
"batch_size": 4,  # 根據 GPU 記憶體調整
```

也可以設置環境變數減少記憶體碎片化：
```bash
export PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True
```

### 4. 訓練後聲音有噪音

確保使用 `alpha=0` 參數進行音頻切片（`voice_clone.py` 預設已設置）：
```bash
.venv/bin/python tools/slice_audio.py input.wav output -40 4000 300 10 500 0.9 0 0 1
#                                                                            ↑ alpha=0
```

### 5. 輸出聲音太小

增加輸入音頻的音量：
```bash
.venv/bin/python voice_clone.py -i video.mp4 -n my_voice -v 5.0
#                                                          ↑ 音量增益 5 倍
```

### 6. 訓練資料多少才夠？

- **最少**: 3 分鐘（效果一般）
- **建議**: 6-10 分鐘（效果良好）
- **最佳**: 30+ 分鐘（效果優秀）

### 7. ModuleNotFoundError 錯誤

如果遇到模組找不到的錯誤，可能需要從原始 GPT-SoVITS 專案複製某些檔案：

```bash
# 從原始 GPT-SoVITS 複製缺失檔案
cp -r /path/to/GPT-SoVITS/tools/audio_sr.py tools/
cp -r /path/to/GPT-SoVITS/tools/AP_BWE_main tools/
cp /path/to/GPT-SoVITS/GPT_SoVITS/sv.py GPT_SoVITS/
cp -r /path/to/GPT-SoVITS/GPT_SoVITS/eres2net GPT_SoVITS/
```

### 8. onnxruntime GPU 警告

如果看到 `onnxruntime is not built with CUDA 12.x support` 警告，這通常不影響功能，可以忽略。如需消除警告，可安裝支援 CUDA 12 的版本：

```bash
uv pip install onnxruntime-gpu
```

### 9. ASR 識別結果為空

**問題**: `logs/{name}/2-name2text.txt` 檔案為空，導致訓練失敗 (ZeroDivisionError)。

**原因**: `onnxruntime` 未安裝或版本不對。

**解決方案**:
```bash
uv pip install onnxruntime
# 重新執行預處理
.venv/bin/python voice_clone.py -i video.mp4 -n my_voice
```

### 10. BigVGAN 導入錯誤

**錯誤訊息**: `ModuleNotFoundError: No module named 'BigVGAN'`

**解決方案**: 已在 `GPT_SoVITS/TTS_infer_pack/TTS.py` 中修正，將 `from BigVGAN.bigvgan` 改為 `from bigvgan`。

## 依賴套件說明

`requirements.txt` 包含以下主要套件：

| 類別 | 套件 | 說明 |
|------|------|------|
| ML 框架 | torch, pytorch-lightning | 深度學習框架 |
| 音頻處理 | librosa, soundfile, ffmpeg-python | 音頻讀寫與處理 |
| NLP | transformers, sentencepiece | 文字處理 |
| ASR | funasr, modelscope | 語音識別 |
| 中文處理 | pypinyin, jieba, cn2an, opencc | 中文文字轉音素 |
| 推理 | onnxruntime, bigvgan, peft, f5-tts | TTS 推理所需 |

## 模型版本

本專案使用 **v2** 版本模型，特點：
- 適合一般品質的訓練資料
- 訓練穩定
- 推理品質良好

如需 v3/v4 或 v2Pro 版本，請使用完整版 GPT-SoVITS。

## 分享你的模型

訓練完成後，可以分享以下檔案讓他人使用你的聲音模型：

```
需要分享的檔案：
├── GPT_weights/{name}-e15.ckpt         # GPT 模型（約 150MB）
├── SoVITS_weights_v2/{name}_e8_s*.pth  # SoVITS 模型（約 80MB）
└── output/{name}/ref_audio.wav         # 參考音頻（3-10秒，幾百 KB）
```

接收者只需：
1. 安裝本專案
2. 下載預訓練模型（`bash download_models.sh`）
3. 將分享的檔案放到對應目錄
4. 使用 `tts_inference.py` 或 Python API 進行推理

## 手動流程

如果需要更細緻的控制，可以分步執行：

```bash
# 1. 提取音頻並調整音量
ffmpeg -i video.mp4 -vn -acodec pcm_s16le -ar 44100 -ac 1 -af "volume=3" raw.wav

# 2. 切片音頻
python tools/slice_audio.py raw.wav output/sliced -34 4000 300 10 500 0.9 0 0 1

# 3. ASR 語音識別
python tools/asr/funasr_asr.py -i output/sliced -o output -s medium -l zh -p float32

# 4. 建立訓練清單（手動編輯 sliced.list）

# 5. 預處理（需要設置環境變數，參考 voice_clone.py）
python GPT_SoVITS/prepare_datasets/1-get-text.py
python GPT_SoVITS/prepare_datasets/2-get-hubert-wav32k.py
python GPT_SoVITS/prepare_datasets/3-get-semantic.py

# 6. 訓練
python GPT_SoVITS/s1_train.py --config_file config.yaml
python GPT_SoVITS/s2_train.py --config config.json
```

## 致謝

本專案基於 [GPT-SoVITS](https://github.com/RVC-Boss/GPT-SoVITS)，感謝原作者的開源貢獻。

## License

本專案遵循 GPT-SoVITS 的 [MIT License](https://github.com/RVC-Boss/GPT-SoVITS/blob/main/LICENSE)。
