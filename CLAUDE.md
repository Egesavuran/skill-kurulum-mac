# skill kurulum mac — Claude için kurulum talimatı

Bu klasör, Claude Code skill'lerini, plugin'lerini ve video araçlarını bir Mac'e kurar. Kullanıcı bu klasörü Claude Code'da açıp "kur" dediğinde aşağıdaki adımları uygula. Kullanıcı teknik biri olmayabilir: işi sen yap, kısa ve Türkçe konuş.

## Adımlar

1. **Homebrew var mı bak:** `command -v brew || ls /opt/homebrew/bin/brew`. Yoksa kullanıcıya Terminal'de şu komutu çalıştırmasını söyle (Mac şifresini ister, şifreyi sen girme):
   ```
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```
2. **Script'i çalıştır** (bu klasörün içinden, arka planda; 10-20 dakika sürebilir):
   ```
   bash kur.sh
   ```
   İnternet yavaşsa ya da yer azsa `bash kur.sh --hizli` (efekt için ~970 MB'lık BiRefNet modelini atlar).
3. **Özeti oku.** `[EKSIK]` satırlarını aşağıdaki "Sorun çözme" ile düzelt, script'i tekrar çalıştır. Tekrar çalıştırmak güvenlidir.
4. **Kullanıcıya söyle:** Claude'u tamamen kapatıp yeniden açsın. Sonra `/efekt`, `/caveman`, `/ponytail`, `/review` komutlarının listede olduğunu kontrol et.
5. **context7:** Kullanıcı Claude'da `/mcp` yazıp context7 > Authenticate ile kendi hesabıyla girer.
6. **caveman notu:** caveman plugin'i her oturumda kısa cevap modunu açar. İstemezse "stop caveman" yazar.

## Kurulanlar

| Ad | Ne işe yarar |
|---|---|
| efekt | Konuşan kafa videosuna 25 kurgu efekti (GitHub: ugursaricam/claude-kurgu-efektleri, Mac için yazılmış orijinal) |
| turkce-ses + Piper | İnternetsiz doğal Türkçe seslendirme (ses dosyası kurulumda HuggingFace'ten iner) |
| Whisper | Videodan yazı dökümü, kelime zamanları |
| FFmpeg, yt-dlp | Video işleme ve indirme |
| scrapling-official + MCP | Korumalı sitelerden veri çekme |
| graphify | Dosyalardan bilgi grafiği |
| gstack | 70+ iş akışı skill'i (review, qa, design, browse…) |
| vercel-react-best-practices, gsap-react, react-email, find-skills | Web/animasyon/e-posta skill'leri, yeni skill bulma |
| rtk, codegraph, headroom | Token tasarrufu, kod haritası, bağlam sıkıştırma |
| Plugin'ler | ponytail, superpowers, mattpocock-skills, andrej-karpathy-skills, ui-ux-pro-max, taste-skill, impeccable, hallmark, claude-hud, last30days, context7, caveman, headroom-skill |

Tüm GitHub linkleri `linkler.txt` içinde (Windows paketinden; Klip ve Windows'a özel araçlar bu Mac paketinde yok).

## Sorun çözme
- **`[EKSIK] plugin: …`**: Claude içinde `/plugin marketplace add <repo>` ve `/plugin install <kimlik>` (liste `kur.sh` içindeki `PLUGINLER`).
- **`[EKSIK] claude komutu`**: Terminal'de `npm install -g @anthropic-ai/claude-code`, sonra script'i tekrar çalıştır.
- **`[EKSIK] efekt`**: `cd ~/.claude/skills/efekt && bash scripts/kurulum.sh` çıktısına bak (`EKSIK_FFMPEG`, `EKSIK_NODE`, `EKSIK_PYTHON`).
- **`[EKSIK] skill: …`**: `skills/<ad>` klasörünü `~/.claude/skills/` içine kopyala.
- **`[EKSIK] gstack`**: `cd ~/.claude/skills/gstack && ./setup`.
- **`[EKSIK] graphify / headroom / Whisper / Piper`**: Terminal'i kapatıp aç (PATH yenilenir), script'i tekrar çalıştır.
- **`[EKSIK] Scrapling`**: `~/.claude/skills/scrapling-official/.venv/bin/scrapling install --force`.

## Güvenlik
- Hiçbir dosyada şifre, token ya da API anahtarı yok.
- codegraph telemetrisi kapatılır.
