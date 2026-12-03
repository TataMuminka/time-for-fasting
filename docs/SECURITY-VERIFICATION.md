# Weryfikacja bezpieczeństwa pobranych narzędzi

**Data:** 2026-11-01  
**Maszyna:** nowy laptop, katalog domowy `~`  
**Zakres:** JDK, Node, Flutter, Android SDK, REA, JADX MCP, Apktool, APK „Czas na Post”

## Szczera odpowiedź

**Nie sprawdziłem sum kontrolnych przed pobraniem i uruchomieniem.**  
Pobrałem narzędzia przez HTTPS z oficjalnych stron i uruchomiłem je, zakładając, że to wystarczy. To nie jest pełna weryfikacja bezpieczeństwa.

Po fakcie wykonałem weryfikację integralności tam, gdzie wydawca publikuje sumy kontrolne. Wyniki poniżej.

## Co zostało zweryfikowane

| Komponent | Źródło | Weryfikacja | Wynik |
|---|---|---|---|
| JDK 21.0.13+9 | Adoptium / GitHub release | SHA-256 archiwum vs metadane Adoptium API: `d7f5d5cf865a2902b70ff549b97586a7d3f234e016f041ab447ea740c7d66d1c` | ✅ zgodne |
| Node 22.23.4 | nodejs.org | SHA-256 archiwum vs `SHASUMS256.txt`: `1805bcd35e6815559bd2eb97db438d3fdb0eb3a5e6a977b7c1badca76337e9ce` | ✅ zgodne |
| Flutter 3.47.9 | storage.googleapis.com | SHA-256 archiwum vs `releases_linux.json`: `25ed8c3c29d51a7353f2a944310b478af8214920639524b19c50a19e6c044c5a` | ✅ zgodne |
| Android cmdline-tools 19.0 | dl.google.com | SHA-1 archiwum vs `repository2-3.xml`: `5fdcc763663eefb86a5b8879697aa6088b041e70` | ✅ zgodne |
| JADX MCP 0.7.1 | GitHub `1013503897/jadx-headless-mcp` | SHA-256 JAR vs opublikowany `.sha256`: `6e5eacf500b64292bfb73c49797c1958f6ee44646e43e868039ae7feb573ff75` | ✅ zgodne |
| REA 6.8.0 | npm registry | SHA-512 tarballa vs `dist.integrity`: `sha512-9QDeRnGqEDzABZyr04eLnBXBv/c6I9/TWu/6M0MD4pEfkySI/BIgwTODIbAReX3C1x6hjw9+Jlx4A2yUSPZ9ww==` | ✅ zgodne |
| Apktool 3.0.3 | GitHub `iBotPeaches/Apktool` | SHA-256 JAR: `dbf930b076c6b9be08d57c449cacefc3bdd6b71ebd59b3066fc0e1f5b14f9423` | ⚠️ brak opublikowanej sumy w release |
| APK „Czas na Post” | własny build | SHA-256: `1047f117cb1b7ec2c82a6abbfbd034ed58a154498e59aaed9bfc988a377f6664`, podpis debug `cbc3e606...` | ✅ spójny z buildem |

## Czego to NIE dowodzi

Sumy kontrolne potwierdzają, że plik jest taki, jaki opublikował wydawca. **Nie są skanem antywirusowym** i nie dowodzą, że w środku nie ma złośliwego kodu.

Czego nie zrobiłem:

- nie uruchomiłem **ClamAV** ani innego skanera malware,
- nie zweryfikowałem **podpisów GPG** tam, gdzie wydawca je publikuje (Node/JDK/Flutter/Android),
- nie analizowałem kodu REA/JADX/Apktool pod kątem backdoorów,
- nie uruchamiałem narzędzi w **kontenerze/VM** — działały bezpośrednio na maszynie,
- nie weryfikowałem każdego pakietu Android SDK osobno; `sdkmanager` pobiera je z metadanymi Google.

## Ocena zaufania

| Komponent | Zaufanie | Uwagi |
|---|---|---|
| JDK Adoptium | wysokie | oficjalny build, suma zgodna |
| Node.js | wysokie | oficjalna strona, suma zgodna; brak GPG |
| Flutter | wysokie | oficjalny Google Storage, suma zgodna |
| Android SDK | wysokie | oficjalny Google, suma cmdline-tools zgodna |
| Apktool | średnie/wysokie | znany projekt open source; brak sumy w release |
| JADX MCP | średnie | **projekt trzeciej strony** (`1013503897`), nie oficjalny JADX; suma zgodna z jego własnym release |
| REA | średnie | **projekt trzeciej strony** (`morluto/rea`), npm integrity zgodne |
| APK „Czas na Post” | wysokie | zbudowany przez nas, podpis debugowy |

## Rekomendacje

1. **Nie analizuj nieznanych APK na „gołym” systemie** — użyj VM/kontenera, szczególnie jeśli APK pochodzi z niezaufanego źródła.
2. REA/JADX to analiza statyczna — **nie uruchamiają APK**, ale parsują niezaufane pliki; to nadal potencjalna powierzchnia ataku.
3. Jeśli chcesz maksymalnej pewności:
   - zweryfikuj podpisy GPG Node/JDK,
   - przeskanuj pobrane pliki ClamAV/VirusTotal (nie wysyłaj prywatnych plików bez zgody),
   - zainstaluj REA/JADX/Apktool w kontenerze,
   - rozważ oficjalny JADX zamiast forka MCP.
4. Zachowaj plik `SHA256SUMS-installed.txt` i sumy w `evidence/verification/` jako dowód.

## Dowody

```text
`~/Projekty/Czas na Post/evidence/verification/`
```

- `jadx.sha256`
- `node-SHASUMS256.txt`
- `jdk.json`
- `flutter-releases.json`
- `repo.xml`
- `rea-pack.txt`
- `SHA256SUMS-installed.txt`

## Wniosek

Po weryfikacji **sumy kontrolne się zgadzają** dla wszystkich komponentów, dla których wydawca je publikuje. To znacząco zmniejsza ryzyko podmiany plików, ale **nie jest gwarancją braku malware**. Jedyne narzędzie bez opublikowanej sumy to Apktool — jego JAR został zapisany z własnym SHA-256, ale nie mam niezależnego potwierdzenia od wydawcy.
