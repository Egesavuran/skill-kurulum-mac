---
name: turkce-ses
description: Türkçe metinden doğal Türkçe ses (seslendirme, dış ses, voiceover) üretir. Piper TTS ve tr_TR-dfki-medium sesiyle, internetsiz, bu bilgisayarda çalışır. Kullanıcı Türkçe seslendirme, yapay ses, "metni oku", dış ses ya da video için Türkçe anlatım istediğinde kullan. İngilizce ve diğer diller için HyperFrames'in "hyperframes tts" (Kokoro) komutu daha iyidir.
---

# Türkçe ses (Piper)

Kokoro'nun Türkçe sesi yok (aksanlı okur). Türkçe için bunu kullan.

## Ses üret
1. Metni UTF-8 bir `.txt` dosyasına yaz.
2. Çalıştır:
   ```
   piper -m ~/.cache/piper/tr_TR-dfki-medium.onnx -i metin.txt -f cikti.wav
   ```
   - Hız: `--length-scale 1.15` daha yavaş, `0.9` daha hızlı.
   - Ses yüksekliği: `--volume 1.2`.
3. Çıktı 22.050 Hz mono WAV. Videoya koymadan önce gerekirse `ffmpeg -i cikti.wav -ar 48000 -ac 2 cikti48.wav`.

## Kontrol
Kelimeler doğru mu diye Whisper ile dök: `whisper cikti.wav --language tr --model small --output_format txt`. Bozuk kelime varsa metni sadeleştir (kısaltma, rakam yerine yazıyla sayı) ve yeniden üret.

## Kurulum (eksikse)
- `uv tool install piper-tts`
- Ses: https://huggingface.co/rhasspy/piper-voices/tree/main/tr/tr_TR/dfki/medium (`.onnx` ve `.onnx.json`) → `~/.cache/piper/`
- Kaynak: https://github.com/OHF-Voice/piper1-gpl (GPL-3.0)
