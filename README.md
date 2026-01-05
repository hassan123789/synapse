# Synapse - AI Memos

> **あらゆる AI との会話を自動保存し、いつでも検索・活用できるメモツール**

[![CI](https://github.com/OWNER/synapse/actions/workflows/ci.yml/badge.svg)](https://github.com/OWNER/synapse/actions/workflows/ci.yml)
[![codecov](https://codecov.io/gh/OWNER/synapse/graph/badge.svg)](https://codecov.io/gh/OWNER/synapse)
[![Flutter](https://img.shields.io/badge/Flutter-3.24+-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10+-0175C2?logo=dart)](https://dart.dev)
[![very_good_analysis](https://img.shields.io/badge/style-very_good_analysis-B22C89.svg)](https://pub.dev/packages/very_good_analysis)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![MS Store](https://img.shields.io/badge/MS%20Store-Ready-blue)](https://apps.microsoft.com)

---

## 📋 目次

1. [概要](#概要)
2. [プラットフォーム対応](#プラットフォーム対応)
3. [機能一覧](#機能一覧)
4. [アーキテクチャ](#アーキテクチャ)
5. [技術スタック](#技術スタック)
6. [ディレクトリ構造](#ディレクトリ構造)
7. [セットアップ](#セットアップ)
8. [開発コマンド](#開発コマンド)
9. [CI/CD](#cicd)
10. [セキュリティ](#セキュリティ)
11. [ビルド・デプロイ](#ビルドデプロイ)
12. [アクセシビリティ対応](#アクセシビリティ対応)
13. [パフォーマンス最適化](#パフォーマンス最適化)
14. [プライバシー](#プライバシー)
15. [ライセンス](#ライセンス)

---

## 概要

**Synapse** は、GitHub Copilot Chat、Claude Desktop、ChatGPT などの AI との会話を自動的に収集・整理するツールです。

### 解決する課題

- AI との会話が散逸して後で探せない
- 複数の AI ツールを使い分けていて管理が煩雑
- 重要な会話のバックアップが取れない

### コンセプト

```
AI会話ファイル → 自動検知 → パース → ローカルDB → 表示/検索/同期
```

---

## プラットフォーム対応

| プラットフォーム    | 配布形態        | ステータス | 特徴                                 |
| ------------------- | --------------- | ---------- | ------------------------------------ |
| **Windows Desktop** | MS Store (MSIX) | ✅ 対応    | ファイル自動監視、システムトレイ常駐 |
| **Web**             | Static Hosting  | ✅ 対応    | ファイルインポート、PWA 対応         |
| **Landing Page**    | Static Hosting  | ✅ 対応    | 製品紹介サイト                       |

---

## 機能一覧

### 🖥️ Desktop 版（MS Store）

| カテゴリ         | 機能                      | 説明                                                |
| ---------------- | ------------------------- | --------------------------------------------------- |
| **自動検知**     | Copilot Chat 監視         | VS Code workspaceStorage を自動監視                 |
| **インポート**   | Claude Desktop インポート | conversations.json からインポート                   |
|                  | ChatGPT インポート        | エクスポートデータからインポート                    |
| **整理**         | ピン留め                  | 重要なメモを固定表示                                |
|                  | アーカイブ                | 完了したメモを非表示                                |
|                  | カラーラベル              | 6 色のカラータグ                                    |
|                  | タグ付け                  | 自由なタグ管理                                      |
| **検索**         | 全文検索                  | タイトル・本文・サマリー検索                        |
|                  | フィルター                | ソース別/日付別/ステータス別                        |
|                  | ソート                    | 更新日/作成日/タイトル順                            |
| **同期**         | Google Drive              | メモをクラウドバックアップ                          |
| **エクスポート** | Markdown                  | 会話を MD 形式で出力                                |
|                  | クリップボード            | 全文コピー                                          |
|                  | 圧縮プロンプト            | 他 AI へのコンテキスト引き継ぎ (LLMLingua-inspired) |
| **AI 要約**      | Gemini 3 Flash            | 会話の自動タイトル・要約生成                        |
| **システム**     | 自動起動                  | Windows 起動時に常駐                                |
|                  | システムトレイ            | 最小化してトレイ常駐                                |
|                  | 単一インスタンス          | 重複起動を防止                                      |
|                  | 通知                      | 新規メモ検出時に通知                                |

### 🌐 Web 版

| カテゴリ       | 機能                             | 説明                                                |
| -------------- | -------------------------------- | --------------------------------------------------- |
| **インポート** | ファイルアップロード             | Claude/ChatGPT のエクスポートファイルをアップロード |
| **整理**       | ピン留め/アーカイブ/カラーラベル | Desktop 版と同等                                    |
| **検索**       | 全文検索/フィルター/ソート       | Desktop 版と同等                                    |
| **同期**       | Google Sign-In                   | Google アカウントでログイン                         |
|                | Google Drive                     | クラウド同期                                        |
| **ストレージ** | IndexedDB (WASM)                 | ブラウザ内 SQLite                                   |
| **オフライン** | PWA 対応                         | Service Worker でオフライン動作                     |

### 📱 共通機能

| 機能                         | 説明                           |
| ---------------------------- | ------------------------------ |
| **ダークモード**             | システム設定に連動             |
| **ハイコントラストモード**   | Windows 設定に連動             |
| **キーボードショートカット** | Ctrl+K(検索)、Escape(クリア)   |
| **Undo 機能**                | ピン・アーカイブ操作の取り消し |
| **スクリーンリーダー対応**   | Semantics API 完全対応         |

---

## アーキテクチャ

### 全体構成

```
┌──────────────────────────────────────────────────────────────┐
│                        Synapse Monorepo                       │
├───────────────────────────┬───────────────────────────────────┤
│         apps/             │           packages/                │
├───────────────────────────┼───────────────────────────────────┤
│  desktop/ (Windows)       │  core/ (Pure Dart)                │
│  - ファイル監視            │  - AIMemo, Message, AISource     │
│  - システムトレイ          │  - WatcherService, ParserService │
│  - 通知                    │  - MemoRepository                │
│  - ネイティブDB(SQLite)    │  - Logger (多層ログシステム)      │
├───────────────────────────┼───────────────────────────────────┤
│  web/ (Browser)           │  ui/ (Flutter Widgets)            │
│  - ファイルインポート      │  - SynapseTheme (Light/Dark/HC)  │
│  - PWA                     │  - MemoCard, SearchBar           │
│  - WebAssembly DB          │  - CardGrid, SkeletonLoader      │
├───────────────────────────┤                                    │
│  landing/ (Static Site)   │                                    │
│  - 製品紹介ページ          │                                    │
└───────────────────────────┴───────────────────────────────────┘
```

### データフロー

```
[AIツール] → [ファイル] → [Watcher] → [Parser] → [Repository] → [Database]
                                                        ↓
                            [UI] ← [Provider(Riverpod)] ← [Stream]
                                                        ↓
                                            [Google Drive Sync]
```

### 状態管理（Riverpod）

```dart
// Desktop版 Provider構成
├── watcherServiceProvider      // ファイル監視サービス
├── memosStreamProvider         // メモリスト（リアルタイム）
├── memoRepositoryProvider      // データアクセス層
├── googleAuthProvider          // Google認証
├── memoSyncProvider            // Google Drive同期
├── sortOptionProvider          // ソート設定
├── filterOptionProvider        // フィルター設定
├── searchQueryProvider         // 検索クエリ
└── importProgressProvider      // インポート進捗

// Web版 Provider構成（Desktop版と類似）
├── memosProvider               // メモリスト
├── memoRepositoryProvider      // データアクセス層
├── googleAuthProvider          // Google Sign-In
├── displayCountProvider        // ページネーション
└── themeSettingsProvider       // テーマ設定
```

---

## 技術スタック

### 共通

| カテゴリ           | パッケージ         | バージョン | 用途                       |
| ------------------ | ------------------ | ---------- | -------------------------- |
| **Framework**      | Flutter            | 3.24+      | クロスプラットフォーム UI  |
| **Language**       | Dart               | 3.10+      | 型安全な開発               |
| **状態管理**       | Riverpod           | 3.1.0      | リアクティブ状態管理       |
| **データベース**   | Drift              | 2.30.0     | 型安全 SQLite ORM          |
| **モデル生成**     | Freezed            | 3.2.3      | Immutable データクラス     |
| **JSON**           | json_serializable  | 6.11.2     | JSON 変換                  |
| **Markdown**       | markdown_widget    | 2.3.2      | Markdown 表示              |
| **暗号化**         | crypto             | 3.0.6      | ハッシュ計算（同期最適化） |
| **AI 要約**        | Gemini API         | 3.0        | タイトル・要約自動生成     |
| **プロンプト圧縮** | LLMLingua-inspired | -          | AI-to-AI Handoff 用圧縮    |

### Desktop 版専用

| カテゴリ               | パッケージ              | 用途                   |
| ---------------------- | ----------------------- | ---------------------- |
| **ファイル監視**       | watcher                 | Copilot Chat 自動検知  |
| **システムトレイ**     | tray_manager            | 常駐アプリ             |
| **ウィンドウ管理**     | window_manager          | カスタムタイトルバー   |
| **単一インスタンス**   | windows_single_instance | 重複起動防止           |
| **自動起動**           | launch_at_startup       | Windows 起動時常駐     |
| **通知**               | local_notifier          | 新規メモ通知           |
| **DB**                 | sqlite3_flutter_libs    | ネイティブ SQLite      |
| **ファイル保存**       | file_selector           | エクスポートダイアログ |
| **OAuth**              | desktop_webview_auth    | Google 認証            |
| **セキュアストレージ** | flutter_secure_storage  | トークン保存           |
| **MSIX**               | msix                    | MS Store パッケージ    |

### Web 版専用

| カテゴリ         | パッケージ         | 用途              |
| ---------------- | ------------------ | ----------------- |
| **DB**           | drift (WASM)       | ブラウザ内 SQLite |
| **ストレージ**   | shared_preferences | ローカル設定      |
| **Google 認証**  | google_sign_in     | Google ログイン   |
| **ファイル選択** | file_picker        | JSON インポート   |

---

## ディレクトリ構造

```
synapse/
├── .github/
│   └── copilot-instructions.md    # Copilot用指示
├── apps/
│   ├── desktop/                   # Windows Desktop アプリ
│   │   ├── lib/
│   │   │   ├── core/              # 定数、ヘルパー
│   │   │   ├── data/
│   │   │   │   ├── database/      # Drift DB定義
│   │   │   │   └── repositories/  # データアクセス
│   │   │   ├── features/
│   │   │   │   ├── home/          # ホーム画面
│   │   │   │   ├── memo_detail/   # 詳細画面
│   │   │   │   ├── settings/      # 設定画面
│   │   │   │   └── splash/        # スプラッシュ
│   │   │   ├── providers/         # Riverpod Provider
│   │   │   │   ├── import_providers.dart
│   │   │   │   ├── memo_providers.dart
│   │   │   │   ├── sync_providers.dart
│   │   │   │   ├── tray_providers.dart
│   │   │   │   └── watcher_providers.dart
│   │   │   ├── services/          # ビジネスロジック
│   │   │   │   ├── auto_start_service.dart
│   │   │   │   ├── chatgpt_import_service.dart
│   │   │   │   ├── claude_desktop_import_service.dart
│   │   │   │   ├── google_auth_service.dart
│   │   │   │   ├── google_drive_service.dart
│   │   │   │   └── notification_service.dart
│   │   │   └── main.dart
│   │   ├── windows/               # Windows固有設定
│   │   └── pubspec.yaml
│   ├── web/                       # Web アプリ
│   │   ├── lib/
│   │   │   ├── core/              # 定数、ページ遷移
│   │   │   ├── data/
│   │   │   │   ├── database/      # WASM DB定義
│   │   │   │   └── repositories/
│   │   │   ├── features/
│   │   │   │   ├── home/
│   │   │   │   ├── import/        # ファイルインポート
│   │   │   │   ├── memo_detail/
│   │   │   │   └── settings/
│   │   │   ├── providers/
│   │   │   └── main.dart
│   │   ├── web/                   # Web固有設定
│   │   └── pubspec.yaml
│   └── landing/                   # ランディングページ
├── packages/
│   ├── core/                      # 共通コアロジック (Pure Dart)
│   │   └── lib/src/
│   │       ├── models/            # データモデル
│   │       │   ├── ai_memo.dart   # AIMemo (freezed)
│   │       │   ├── ai_source.dart # AISource (freezed)
│   │       │   └── message.dart   # Message (freezed)
│   │       ├── repositories/
│   │       │   └── memo_repository.dart  # 抽象リポジトリ
│   │       ├── services/
│   │       │   ├── parser_service.dart   # JSON→AIMemo変換
│   │       │   └── watcher_service.dart  # ファイル監視
│   │       └── utils/
│   │           └── logger/        # 多層ログシステム
│   │               ├── log_level.dart
│   │               ├── log_entry.dart
│   │               ├── log_service.dart
│   │               ├── console_output.dart
│   │               ├── file_output.dart
│   │               └── memory_output.dart
│   └── ui/                        # 共通UIコンポーネント
│       └── lib/src/
│           ├── theme/
│           │   └── synapse_theme.dart   # Light/Dark/HighContrast
│           └── widgets/
│               ├── memo_card.dart       # メモカード
│               ├── search_bar.dart      # 検索バー
│               ├── card_grid.dart       # グリッドレイアウト
│               └── skeleton_loader.dart # 読込スケルトン
├── docs/                          # ドキュメント
├── PRIVACY.md                     # プライバシーポリシー
├── melos.yaml                     # Melosスクリプト定義
├── pubspec.yaml                   # ワークスペース定義
└── README.md
```

---

## セットアップ

### 必要環境

| 項目    | バージョン         |
| ------- | ------------------ |
| Flutter | 3.24.0+            |
| Dart    | 3.10.0+            |
| Melos   | 7.0.0+             |
| Windows | 10/11 (Desktop 版) |
| Chrome  | 最新版 (Web 版)    |

### インストール手順

```bash
# 1. リポジトリをクローン
git clone https://github.com/YOUR_USERNAME/synapse.git
cd synapse

# 2. Melosをインストール（未インストールの場合）
dart pub global activate melos

# 3. 依存関係をインストール
melos bootstrap

# 4. コード生成（freezed, drift, riverpod_generator）
melos gen
```

---

## 開発コマンド

### Melos コマンド一覧

| コマンド              | 説明                      |
| --------------------- | ------------------------- |
| `melos bootstrap`     | 依存関係インストール      |
| `melos run:desktop`   | Desktop 版起動 (Windows)  |
| `melos run:web`       | Web 版起動 (Chrome)       |
| `melos build:windows` | Windows Release ビルド    |
| `melos build:web`     | Web Release ビルド        |
| `melos msix`          | MSIX パッケージ作成       |
| `melos gen`           | コード生成 (build_runner) |
| `melos analyze`       | 静的解析                  |
| `melos test`          | 全テスト実行              |
| `melos format`        | コードフォーマット        |
| `melos clean`         | クリーンビルド            |

### 個別コマンド

```bash
# Desktop版をデバッグ実行
cd apps/desktop
flutter run -d windows

# Web版をデバッグ実行
cd apps/web
flutter run -d chrome --web-port 5555

# 特定パッケージのコード生成
cd packages/core
dart run build_runner build --delete-conflicting-outputs
```

---

## CI/CD

### GitHub Actions ワークフロー

| ワークフロー                       | トリガー     | 内容                                           |
| ---------------------------------- | ------------ | ---------------------------------------------- |
| **CI** (`ci.yml`)                  | Push/PR      | Lint, Test, Build                              |
| **Release** (`release.yml`)        | Tag `v*`     | SBOM 生成, Windows/Web ビルド, GitHub Releases |
| **Docs** (`docs.yml`)              | Push to main | dartdoc 生成, GitHub Pages デプロイ            |
| **Commit Lint** (`commitlint.yml`) | PR           | Conventional Commits 検証                      |

### DORA メトリクス目標（世界最高水準）

| メトリクス            | Elite レベル | 達成方法                   |
| --------------------- | ------------ | -------------------------- |
| Deployment Frequency  | オンデマンド | タグで自動リリース         |
| Lead Time for Changes | < 1 日       | PR → マージ → 自動デプロイ |
| Change Failure Rate   | < 5%         | 90%+ テストカバレッジ      |
| MTTR                  | < 1 時間     | SBOM + 自動ロールバック    |

### Conventional Commits

```text
feat(core): add prompt compression service
fix(desktop): resolve file watcher memory leak
docs: update README with CI/CD section
chore(deps): bump flutter to 3.24
```

---

## セキュリティ

### 実装済みセキュリティ対策

| 対策                | 説明                                              |
| ------------------- | ------------------------------------------------- |
| **Dependabot**      | 依存関係の脆弱性を週次スキャン                    |
| **SBOM 生成**       | SPDX/CycloneDX 形式でソフトウェア部品表を自動生成 |
| **Secret Scanning** | GitHub によるシークレット漏洩検知                 |
| **静的解析**        | very_good_analysis + DCM メトリクス               |

### セキュリティポリシー

脆弱性を発見した場合は [SECURITY.md](SECURITY.md) を参照してください。

---

## ビルド・デプロイ

### Desktop 版（MS Store）

```bash
# 1. Releaseビルド
cd apps/desktop
flutter build windows --release

# 2. MSIXパッケージ作成
flutter pub run msix:create

# 3. 出力先
# build/windows/x64/runner/Release/synapse_desktop.msix
```

#### MSIX 設定 (pubspec.yaml)

```yaml
msix_config:
  display_name: Synapse AI Memos
  publisher_display_name: ZAIN14
  publisher: CN=BF07BCD6-865E-48FF-A5C7-40E08410F1ED
  identity_name: ZAIN14.SynapseAIMemos
  msix_version: 0.1.0.0
  logo_path: windows/runner/resources/app_icon.ico
  capabilities: internetClient
  languages: en-us, ja-jp
  store: true
```

### Web 版

```bash
# 1. Releaseビルド
cd apps/web
flutter build web --release

# 2. 出力先
# build/web/

# 3. デプロイ（Vercel, Netlify, Firebase Hostingなど）
```

---

## アクセシビリティ対応

### 準拠基準

| 基準                     | レベル       | 対応状況 |
| ------------------------ | ------------ | -------- |
| **WCAG 2.2**             | AA           | ✅ 準拠  |
| **Material Design**      | Touch Target | ✅ 48dp  |
| **Apple HIG**            | Touch Target | ✅ 44pt  |
| **MS Store Policy 10.4** | Usability    | ✅ 準拠  |

### 実装内容

| 機能                         | 実装                           |
| ---------------------------- | ------------------------------ |
| **スクリーンリーダー**       | 全ウィジェットに Semantics API |
| **タッチターゲット**         | 最小 48x48dp (テーマで強制)    |
| **コントラスト比**           | 4.5:1 以上 (WCAG AA)           |
| **キーボードナビゲーション** | Tab/Arrow/Escape 対応          |
| **フォーカス表示**           | 明確なフォーカスリング         |
| **Undo 機能**                | 重要操作の取り消し             |
| **色覚多様性**               | アイコン+テキスト併用          |
| **テキスト拡大**             | 1.0〜2.0 倍対応                |
| **ハイコントラスト**         | Windows 設定連動               |

### テーマ設定

```dart
// SynapseTheme クラス
├── light()          // ライトテーマ
├── dark()           // ダークテーマ
├── highContrast()   // ハイコントラスト (WCAG AAA: 7:1)
├── minTouchTargetSize = 48.0
├── minContrastRatioNormal = 4.5
└── minContrastRatioLarge = 3.0
```

---

## パフォーマンス最適化

### 実装済み最適化

| 項目                  | 実装                              |
| --------------------- | --------------------------------- |
| **RepaintBoundary**   | 各カードの再描画分離              |
| **const Constructor** | 最大限の const 活用               |
| **Isolate**           | JSON パースをバックグラウンド実行 |
| **Lazy Loading**      | ページネーション (30 件/ページ)   |
| **cacheExtent**       | ビューポート外 500px をキャッシュ |
| **ValueKey**          | リストアイテムの効率的な再利用    |
| **Stream 最適化**     | debounce 付きファイル監視         |

### レスポンス時間目標（Nielsen Norman Group 基準）

| 目標                     | 時間    | 対応                          |
| ------------------------ | ------- | ----------------------------- |
| **即座のフィードバック** | < 100ms | splashColor/highlightColor    |
| **フロー維持**           | < 1s    | 非同期処理 + ローディング表示 |
| **注意維持限界**         | < 10s   | プログレスバー必須            |

---

## プライバシー

### データの取り扱い

| データ            | 保存場所                       | 用途         |
| ----------------- | ------------------------------ | ------------ |
| AI チャット履歴   | ローカル (`%APPDATA%\synapse`) | メモ表示     |
| アプリ設定        | ローカル                       | 動作設定     |
| Google アカウント | Google Drive (オプション)      | クラウド同期 |

### 第三者への共有

- **なし** - ユーザーデータは第三者に共有されません
- Google Drive 同期はユーザー自身のドライブに保存

詳細は [PRIVACY.md](PRIVACY.md) を参照してください。

---

## ライセンス

MIT License - 詳細は [LICENSE](LICENSE) ファイルを参照してください。

---

## 貢献

Issue や Pull Request は歓迎します。大きな変更の場合は、事前に Issue で議論してください。

```bash
# 開発フロー
1. Fork
2. Feature branch (git checkout -b feature/amazing-feature)
3. Commit (git commit -m 'Add amazing feature')
4. Push (git push origin feature/amazing-feature)
5. Pull Request
```

---

## 連絡先

- **GitHub Issues**: バグ報告・機能要望
- **Email**: (プライバシーポリシーに記載)

---

Made with ❤️ using Flutter
