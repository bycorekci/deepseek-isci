#!/usr/bin/env python
"""Basit web arama: Bing, olmazsa DuckDuckGo HTML. Çıktı: JSON liste."""
import argparse, json, sys, urllib.parse as up
import base64
import requests
from bs4 import BeautifulSoup

UA = {"User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0 Safari/537.36",
      "Accept-Language": "tr-TR,tr;q=0.9,en;q=0.8"}

def ddg(q, n, lang):
    data = {"q": q}
    if lang == "tr": data["kl"] = "tr-tr"
    r = requests.post("https://html.duckduckgo.com/html/", data=data, headers=UA, timeout=20)
    r.raise_for_status()
    s = BeautifulSoup(r.text, "html.parser"); out = []
    for res in s.select("div.result"):
        a = res.select_one("a.result__a")
        if not a: continue
        href = a.get("href", "")
        if "uddg=" in href:
            href = up.unquote(up.parse_qs(up.urlparse(href).query).get("uddg", [href])[0])
        if "duckduckgo.com/y.js" in href: continue  # reklam
        sn = res.select_one(".result__snippet")
        out.append({"title": a.get_text(" ", strip=True), "url": href,
                    "snippet": sn.get_text(" ", strip=True) if sn else ""})
        if len(out) >= n: break
    return out

def bing_url(h):
    # bing.com/ck/a?...&u=a1<base64url> → gerçek URL
    try:
        u = up.parse_qs(up.urlparse(h).query).get("u", [""])[0]
        if u.startswith("a1"):
            b = u[2:]; b += "=" * (-len(b) % 4)
            return base64.urlsafe_b64decode(b).decode("utf-8")
    except Exception:
        pass
    return h

def bing(q, n, lang):
    params = {"q": q}
    if lang == "tr": params.update({"setlang": "tr", "cc": "TR"})
    r = requests.get("https://www.bing.com/search", params=params, headers=UA, timeout=20)
    r.raise_for_status()
    s = BeautifulSoup(r.text, "html.parser"); out = []
    for li in s.select("li.b_algo"):
        a = li.select_one("h2 a")
        if not a: continue
        p = li.select_one(".b_caption p") or li.select_one("p")
        out.append({"title": a.get_text(" ", strip=True), "url": bing_url(a.get("href", "")),
                    "snippet": p.get_text(" ", strip=True) if p else ""})
        if len(out) >= n: break
    return out

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sorgu", nargs="+"); ap.add_argument("-n", type=int, default=8)
    ap.add_argument("-l", default=""); a = ap.parse_args()
    q = " ".join(a.sorgu); errs = []
    for name, fn in (("bing", bing), ("duckduckgo", ddg)):
        try:
            res = fn(q, a.n, a.l)
            if res:
                print(json.dumps({"motor": name, "sorgu": q, "sonuclar": res}, ensure_ascii=False, indent=1)); return
            errs.append(f"{name}: sonuç yok")
            print(f"[ara] {name}: sonuç yok, sıradaki motor", file=sys.stderr)
        except Exception as e:
            errs.append(f"{name}: {e}")
            print(f"[ara] {name}: {e}", file=sys.stderr)
    print(json.dumps({"hata": errs, "oneri": "WebFetch ile https://www.bing.com/search?q=... dene"}, ensure_ascii=False)); sys.exit(1)

if __name__ == "__main__":
    main()
