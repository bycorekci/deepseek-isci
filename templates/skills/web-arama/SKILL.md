---
name: web-arama
description: Web'de arama yapma yöntemi (bu ortamda WebSearch aracı YOK). Güncel bilgi, kaynak, haber, fiyat, doküman, "internette ara", "araştır", "kaynak bul" gereken her işte kullan. Önce ara.py ile sonuç listesi al, sonra WebFetch ile en iyi sayfaları oku.
---

# Web arama (WebSearch yerine)

Bu ortamda WebSearch aracı yok. Arama iki adımda yapılır:

## 1. Sonuç listesi al
Bash ile (çıktı JSON: title, url, snippet):
```bash
python "$CLAUDE_CONFIG_DIR/skills/web-arama/ara.py" "arama sorgusu" -n 8
```
- `-l tr` → Türkçe sonuç öncelikli (varsayılan bölge yok). `-n` sonuç sayısı (varsayılan 8).
- Script Bing'i, olmazsa DuckDuckGo'yu dener. Hata verirse (ağ/sandbox engeli) WebFetch ile
  `https://www.bing.com/search?q=<URL-encode sorgu>` aç, prompt: "Sonuçların başlık, URL ve özetlerini listele".
- Bir site bot doğrulaması/CAPTCHA gösterirse aşmaya çalışma; başka kaynağa geç.

## 2. Sayfaları oku
En alakalı 3-5 sonucu WebFetch ile aç; prompt'ta ne aradığını net yaz ("şu soruya cevap veren rakamları ve tarihleri çıkar").

## Kurallar
- Kısa sorgular (2-5 kelime) daha iyi sonuç verir; gerekirse sorguyu farklı kelimelerle tekrarla, İngilizce de dene.
- Birincil kaynağı tercih et (resmi site, doküman, makale) — içerik çiftliklerini ele.
- Her bilgiyi kaynağına bağla: raporda `[başlık](url)` olarak ver. Sayfada görmediğin bilgiyi yazma.
- Tarih önemliyse sayfanın yayın tarihini kontrol et; eski bilgiyi "tarih: …" diye işaretle.
- Çelişen kaynaklar varsa ikisini de belirt.
