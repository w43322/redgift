# redgift

Cross-platform Flutter client wrapping RedGifs with native background downloading, full playback metadata archival, configurable page cleanup, and persistent session management.

Targets: **Windows**, **macOS**, and **iOS**.

## Features

- **Unified Single Toolbar**
  - Combines browser controls (`Back`, `Forward`, `Reload`, `Home`), **Download active media**, and section navigation (`Browse`, `Downloads` with live active badge, `Settings`) in one bar.
  - Configurable **Top** (`Scaffold.appBar`) or **Bottom** (`Scaffold.bottomNavigationBar`) placement in Settings.
- **Active Media Downloader (Video & Image)**
  - One-click toolbar download detects the currently active player in continuous feeds, paged/fullscreen feeds, and watch pages.
  - Supports both videos (`.mp4`, `.webm`, `.m4v`) and images (`.jpg`, `.jpeg`, `.png`, `.webp`, `.gif`), with anti-hotlink headers and session cookies.
  - Smooth native WebView screenshot-to-downloads fly animation (cropped to media content without letterboxing).
- **Full Playback Metadata Archive & Live Refresh**
  - Captures complete playback metadata into local Drift/SQLite storage: creator username/avatar/verified badge, published date, description, tags, niches, views, likes, resolution, duration, audio flag, file size, and raw v2 API JSON.
  - Reconstructs a full local playback/preview page (including inline zoomable image viewer).
  - Opening a downloaded item immediately renders local archived data and silently fetches the latest metadata from the RedGifs v2 API (marking remote 404/410 items as archived without losing local data).
- **Configurable Page Cleanup**
  - Settings includes 3 collapsible groups persisted locally:
    - **Global Chrome**: Top bar promo tabs (`Watch Live Sex` / `AI Porn`), announcement banner below search, right OnlyFans sidebar (layout-participating slots use transparent placeholders to preserve centering).
    - **Continuous Feed** (Home & Niche): External ad cards (keeps normal `boost`/`promotion` creator videos), Trending Niches, Trending Creators, OnlyFans module, Niches You Might Also Like, Live Cam / Join Live.
    - **Paged Feed** (Explore, Creator, etc.): External ad cards, Suggested Creators, OnlyFans module, Live Cam / Join Live.
- **Account & Session Management**
  - Persists Windows WebView2 session data in a dedicated `userDataFolder` (`%APPDATA%\com.redgift\redgift\webview2_data`) so rebuilds never wipe login state.
  - Detects signed-in status from RedGifs `localStorage`, supports popup login windows (`onCreateWindow`), and provides one-click **Clear Session**.
- **Cross-Platform Download Proxy**
  - Supports **System** (auto-detects Windows Registry proxy, macOS `scutil --proxy`, or native iOS `URLSession`), **Manual** (`host:port`), and **Direct** modes—hot-applied without restarting.
- **Developer Tools**
  - Built-in **Export DOM Snapshot** in Settings dumps live rendered HTML and landmark selectors to `.debug/` (gitignored) without interrupting a running VS Code `F5` debug session.

## Getting Started

### Prerequisites

- **Flutter SDK** `>=3.47.0` (tested with `3.50.1` / Dart `3.14.0`)
- **Windows desktop**:
  - Visual Studio 2022 (or Build Tools 2022) with *Desktop development with C++* and Windows 10/11 SDK
  - Windows **Developer Mode** enabled (required for Flutter plugin symlinks)
  - `nuget.exe` in `PATH` (required by `flutter_inappwebview_windows`)
  - If using a local HTTP proxy, set `NO_PROXY=localhost,127.0.0.1,::1`

### Run & Develop

```bash
# Install dependencies
flutter pub get

# Run on Windows desktop (or press F5 in VS Code)
flutter run -d windows

# Static analysis & unit/widget tests
flutter analyze
flutter test

# Regenerate Drift database code after editing app_database.dart
dart run build_runner build
```

## Project Structure

```text
lib/
├── main.dart                                  # App bootstrap, settings, Windows WebViewEnvironment
├── app/
│   ├── app.dart                               # Material 3 dark theme root
│   └── home_shell.dart                        # Unified toolbar & top/bottom Scaffold shell
├── core/
│   ├── download/                              # DownloadManager & DownloadRequest
│   ├── network/                               # SystemProxyDetector & RedgifsMetadataService
│   ├── settings/                              # AppSettingsController (JSON persistence)
│   └── storage/                               # Drift SQLite AppDatabase
└── features/
    ├── browser/                               # BrowserTab, BrowserBridge, fly animation
    ├── downloads/                             # Downloads list & reconstructed playback page
    └── settings/                              # Account, Toolbar, Proxy, Hide Elements, DOM Snapshot
assets/
├── css/redgifs_overlay.css                    # Scoped element-hiding stylesheets
└── js/redgifs_injector.js                     # Active media/metadata extractor & DOM tagger
```
