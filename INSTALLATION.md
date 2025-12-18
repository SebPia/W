# PM Stack - Installation Guide for Testers

## Zbudowane wersje

### 📱 Android (APK)
**Plik:** `build/app/outputs/flutter-apk/app-release.apk` (26.3MB)

**Instalacja:**
1. Skopiuj plik `app-release.apk` na telefon (USB, Google Drive, email)
2. Na telefonie włącz "Instalacja z nieznanych źródeł":
   - Settings → Security → Unknown sources (lub Install unknown apps)
3. Otwórz pobrany plik APK
4. Zainstaluj i uruchom

**Wymagania:** Android 5.0+ (API 21)

---

### 🐧 Linux
**Plik:** `build/linux/x64/release/bundle/` (cały folder)

**Instalacja:**
```bash
# Opcja 1: Uruchom bezpośrednio
./build/linux/x64/release/bundle/pmstack_flutter

# Opcja 2: Skopiuj do /opt (systemwide)
sudo cp -r build/linux/x64/release/bundle /opt/pmstack
sudo ln -s /opt/pmstack/pmstack_flutter /usr/local/bin/pmstack

# Teraz możesz uruchomić:
pmstack
```

**Wymagania:**
- Ubuntu 20.04+ / Fedora 33+ / Arch Linux
- GTK 3.x, libblkid, liblzma

---

### 🪟 Windows
**Budowanie (wymagane na maszynie Windows):**
```powershell
# 1. Sklonuj repo na Windows
git clone <repo-url>
cd pmstack_flutter

# 2. Pobierz zależności
flutter pub get

# 3. Zbuduj
flutter build windows --release

# Wynik: build\windows\x64\runner\Release\
```

**Instalacja:**
1. Skopiuj cały folder `build\windows\x64\runner\Release\` gdziekolwiek
2. Uruchom `pmstack_flutter.exe`
3. (Opcjonalnie) Dodaj do PATH lub stwórz skrót na pulpicie

**Wymagania:** Windows 10/11 64-bit

---

### 🍎 macOS
**Budowanie (wymagane na maszynie macOS):**
```bash
# 1. Sklonuj repo
git clone <repo-url>
cd pmstack_flutter

# 2. Pobierz zależności
flutter pub get

# 3. Zbuduj
flutter build macos --release

# Wynik: build/macos/Build/Products/Release/pmstack_flutter.app
```

**Instalacja:**
1. Przeciągnij `pmstack_flutter.app` do `/Applications`
2. Uruchom z Launchpada lub Findera

**Wymagania:** macOS 10.14+

---

## 📁 Gdzie są dane aplikacji?

| System | Ścieżka |
|--------|---------|
| Linux | `~/.config/pmstack/` |
| Windows | `%APPDATA%\pmstack\` |
| macOS | `~/Library/Application Support/pmstack/` |
| Android | `/data/data/com.example.pmstack_flutter/` |

**Pliki konfiguracyjne:**
- `settings.json` - główne ustawienia
- `credentials.enc` - zaszyfrowane hasła
- `projects.json` - lista projektów

---

## 🔧 Rozwiązywanie problemów

### Linux: Brakujące biblioteki
```bash
# Ubuntu/Debian
sudo apt install libgtk-3-0 libblkid1 liblzma5

# Fedora
sudo dnf install gtk3 libblkid xz-libs

# Arch
sudo pacman -S gtk3 util-linux xz
```

### Android: "App not installed"
- Sprawdź czy masz wystarczająco miejsca
- Odinstaluj starą wersję jeśli była
- Włącz "USB Debugging" i spróbuj przez `adb install app-release.apk`

### Windows: Brak DLL
- Zainstaluj [Visual C++ Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe)

---

## 🚀 Funkcje do testowania

1. **Dashboard** - karty serwisów z badge'ami statusu
2. **Password Manager** - import z KeePass (CSV)
3. **Database Manager** - połączenie MySQL/PostgreSQL
4. **Terminal** - wbudowany terminal
5. **AI Chat** - LM Studio, OpenAI, Claude, Groq, Gemini
6. **File Manager** - przeglądarka plików
7. **Settings** - motywy jasny/ciemny, konfiguracja AI

---

## 📞 Zgłaszanie błędów

Przy zgłaszaniu błędu podaj:
- System operacyjny i wersję
- Kroki do reprodukcji
- Screenshot jeśli możliwe
- Logi z `~/.config/pmstack/logs/` (Linux) lub odpowiednik

