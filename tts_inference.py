#!/usr/bin/env python3
"""
GPT-SoVITS TTS 推理腳本

簡單的命令列介面，使用訓練好的模型進行語音合成。

Usage:
    python tts_inference.py --gpt <gpt_weight> --sovits <sovits_weight> --ref <ref_audio> --text "要合成的文字"

Example:
    python tts_inference.py \
        --gpt GPT_weights/my_voice-e15.ckpt \
        --sovits SoVITS_weights_v2/my_voice_e8_s96.pth \
        --ref output/my_voice/ref_audio.wav \
        --text "你好，這是語音合成測試。" \
        --output output.wav
"""

import argparse
import os
import sys

# 設置 PYTHONPATH 以支援 GPT_SoVITS 模組導入
project_root = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, project_root)
sys.path.insert(0, os.path.join(project_root, "GPT_SoVITS"))


def main():
    parser = argparse.ArgumentParser(
        description="GPT-SoVITS TTS 語音合成",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )

    parser.add_argument("--gpt", required=True, help="GPT 模型權重路徑")
    parser.add_argument("--sovits", required=True, help="SoVITS 模型權重路徑")
    parser.add_argument("--ref", required=True, help="參考音頻路徑 (3-10秒)")
    parser.add_argument("--text", required=True, help="要合成的文字")
    parser.add_argument("--output", "-o", default="output.wav", help="輸出音頻路徑")
    parser.add_argument("--lang", default="zh", help="文字語言 (zh/en/ja/ko/yue)")
    parser.add_argument("--ref-text", default="", help="參考音頻的文字內容（可選）")
    parser.add_argument("--ref-lang", default="zh", help="參考音頻的語言")
    parser.add_argument("--speed", type=float, default=1.0, help="語速 (0.5-2.0)")
    parser.add_argument("--top-k", type=int, default=15, help="採樣 top-k")
    parser.add_argument("--top-p", type=float, default=1.0, help="採樣 top-p")
    parser.add_argument("--temperature", type=float, default=1.0, help="溫度")
    parser.add_argument("--seed", type=int, default=-1, help="隨機種子 (-1 為隨機)")

    args = parser.parse_args()

    # 檢查檔案存在
    for path, name in [(args.gpt, "GPT 模型"), (args.sovits, "SoVITS 模型"), (args.ref, "參考音頻")]:
        if not os.path.exists(path):
            print(f"錯誤: 找不到{name}: {path}")
            sys.exit(1)

    print("=" * 50)
    print("GPT-SoVITS TTS 語音合成")
    print("=" * 50)
    print(f"GPT 模型:    {args.gpt}")
    print(f"SoVITS 模型: {args.sovits}")
    print(f"參考音頻:    {args.ref}")
    print(f"輸入文字:    {args.text}")
    print(f"輸出路徑:    {args.output}")
    print("=" * 50)

    # 載入模型
    print("\n正在載入模型...")

    import soundfile as sf
    from GPT_SoVITS.TTS_infer_pack.TTS import TTS, TTS_Config

    config = TTS_Config()
    config.version = "v2"
    tts = TTS(config)

    tts.init_t2s_weights(args.gpt)
    tts.init_vits_weights(args.sovits)

    print("模型載入完成！")

    # 執行 TTS
    print("\n正在合成語音...")

    inputs = {
        "text": args.text,
        "text_lang": args.lang,
        "ref_audio_path": args.ref,
        "prompt_text": args.ref_text,
        "prompt_lang": args.ref_lang,
        "top_k": args.top_k,
        "top_p": args.top_p,
        "temperature": args.temperature,
        "text_split_method": "cut5",
        "speed_factor": args.speed,
        "seed": args.seed,
    }

    result = tts.run(inputs)

    # 儲存音頻
    for sr, audio in result:
        sf.write(args.output, audio, sr)
        print(f"\n✅ 音頻已儲存到: {args.output}")
        print(f"   採樣率: {sr} Hz")
        print(f"   時長: {len(audio) / sr:.2f} 秒")


if __name__ == "__main__":
    main()
