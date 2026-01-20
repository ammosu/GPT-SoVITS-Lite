# Pretrained Models

此目錄用於存放預訓練模型。執行 `bash download_models.sh` 會自動下載到此處。

## 目錄結構

下載完成後，目錄結構應如下：

```
pretrained_models/
├── gsv-v2final-pretrained/
│   ├── s1bert25hz-5kh-longer-epoch=12-step=369668.ckpt  # GPT 預訓練
│   ├── s2G2333k.pth                                      # SoVITS Generator
│   └── s2D2333k.pth                                      # SoVITS Discriminator
│
├── chinese-roberta-wwm-ext-large/                        # BERT 模型
│   ├── config.json
│   ├── pytorch_model.bin
│   └── ...
│
└── chinese-hubert-base/                                  # HuBERT 模型
    ├── config.json
    ├── pytorch_model.bin
    └── ...
```

## 手動下載

如果自動下載失敗，可以手動下載：

### GPT-SoVITS v2 預訓練模型
- **來源**: https://huggingface.co/lj1995/GPT-SoVITS
- **檔案**: `gsv-v2final-pretrained/` 目錄下所有檔案

### Chinese BERT
- **來源**: https://huggingface.co/hfl/chinese-roberta-wwm-ext-large
- **放置位置**: `chinese-roberta-wwm-ext-large/`

### Chinese HuBERT
- **來源**: https://huggingface.co/TencentGameMate/chinese-hubert-base
- **放置位置**: `chinese-hubert-base/`

## 模型大小

| 模型 | 大小 |
|------|------|
| s1bert25hz (GPT) | ~100 MB |
| s2G2333k (SoVITS-G) | ~200 MB |
| s2D2333k (SoVITS-D) | ~100 MB |
| chinese-roberta | ~1.3 GB |
| chinese-hubert | ~400 MB |
| **總計** | **~2.1 GB** |
