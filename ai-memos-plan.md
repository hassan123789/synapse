# AI Memos - 計画書

> **目的**: あらゆるAIとの会話を自動保存し、いつでもどこでも検索・活用できるメモツール
>
> **フェーズ**: まず自分用に作る → 改善 → 一般公開

---

## 🎯 技術選定（2024-12-31 確定）

### 採用: Flutter Desktop

| 観点 | 選定理由 | 出典 |
|------|----------|------|
| **MS Store対応** | `msix` パッケージでネイティブMSIX生成（Flutter Favorite認定） | [pub.dev/packages/msix](https://pub.dev/packages/msix) |
| **マルチプラットフォーム** | Windows/macOS/Linux/iOS/Android/Web 全対応 | [flutter.dev](https://flutter.dev) |
| **ファイル監視** | `watcher` パッケージ（Dart公式、686万DL） | [pub.dev/packages/watcher](https://pub.dev/packages/watcher) |
| **システムトレイ** | `tray_manager`（Windows/macOS/Linux対応） | [pub.dev/packages/tray_manager](https://pub.dev/packages/tray_manager) |
| **モノレポ管理** | `melos` (FlutterFire, Flame等が採用) | [melos.invertase.dev](https://melos.invertase.dev/) |
| **ローカルDB** | `drift`（SQLite、Flutter Favorite認定） | [pub.dev/packages/drift](https://pub.dev/packages/drift) |

### 不採用: Tauri 2.0

| 問題点 | 詳細 | 出典 |
|--------|------|------|
| **MSIX非対応** | Issue #8548 "Not planned" でクローズ | [GitHub Issue](https://github.com/tauri-apps/tauri/issues/8548) |
| **MS Store問題** | パス解決バグ報告あり (Issue #9936) | [GitHub Issue](https://github.com/tauri-apps/tauri/issues/9936) |

---

## 📋 概要

### 解決する課題

| 課題 | 現状 | 解決策 |
|------|------|--------|
| AIとの会話が消える | 各ツールに散らばって見つからない | 自動収集・一元管理 |
| 過去の解決策を忘れる | 同じ質問を何度もする | 検索可能なメモ化 |
| デバイス間で共有できない | PCでしか見れない | クラウド同期（将来） |

### ターゲット

**Phase 1**: 自分（開発者、AIヘビーユーザー）
**Phase 2+**: 同じ課題を持つ開発者・ナレッジワーカー

---

## 🏗️ アーキテクチャ

### プロダクト構成

```text
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│   「AI Memos」をインストール                                 │
│                                                             │
│   ┌─────────────────────────────────────────────────────┐   │
│   │        🏠 メインアプリ (デスクトップ / Flutter)       │   │
│   │                                                     │   │
│   │  ✅ 監視（Copilot, Claude Desktop等を自動保存）      │   │
│   │  ✅ Keep風メモUI                                    │   │
│   │  ✅ 検索・編集・タグ                                 │   │
│   │  ✅ 設定                                            │   │
│   │  ✅ システムトレイ常駐                               │   │
│   └─────────────────────────────────────────────────────┘   │
│                                                             │
│   オプションで追加:                                          │
│                                                             │
│   ┌──────────┐  ┌──────────┐  ┌──────────┐               │
│   │ VS Code  │  │ Chrome   │  │ Mobile   │               │
│   │  拡張    │  │  拡張    │  │  アプリ  │               │
│   └──────────┘  └──────────┘  └──────────┘               │
│   「エディター  「ブラウザ   「スマホ                       │
│    でも見れる」   でも見れる」  でも見れる」                  │
│                                                             │
└─────────────────────────────────────────────────────────────┘

            全て同じフォルダを参照: ~/.ai-memos/
```

### Melosモノレポ構成（Flutter用）

```text
ai-memos/
├── pubspec.yaml                 ← ルート（Melos 7.x workspace定義）
├── melos.yaml                   ← Melosスクリプト定義（オプション）
│
├── apps/
│   ├── desktop/                 ← メインアプリ (Flutter Desktop)
│   │   ├── pubspec.yaml
│   │   ├── lib/
│   │   │   ├── main.dart
│   │   │   ├── features/
│   │   │   │   ├── memo_list/
│   │   │   │   ├── search/
│   │   │   │   └── settings/
│   │   │   └── core/
│   │   └── windows/             → Windows固有設定
│   │
│   ├── vscode/                  ← VS Code拡張 (TypeScript)
│   │   └── src/
│   │       ├── extension.ts
│   │       └── webview/
│   │
│   └── mobile/                  ← Flutter Mobile（将来）
│       └── pubspec.yaml
│
├── packages/
│   ├── core/                    ← 共通ロジック (Pure Dart)
│   │   ├── pubspec.yaml
│   │   └── lib/
│   │       ├── models/
│   │       │   └── memo.dart
│   │       ├── services/
│   │       │   ├── watcher_service.dart
│   │       │   └── parser_service.dart
│   │       └── repositories/
│   │           └── memo_repository.dart
│   │
│   └── ui/                      ← 共通UIコンポーネント (Flutter)
│       ├── pubspec.yaml
│       └── lib/
│           └── widgets/
│               ├── memo_card.dart
│               ├── search_bar.dart
│               └── card_grid.dart
│
└── dev_dependencies:
    └── melos: ^7.3.0
```

### 技術スタック詳細

| カテゴリ | パッケージ | バージョン | 用途 |
|---------|-----------|-----------|------|
| **UI** | Flutter | 3.x | クロスプラットフォームUI |
| **状態管理** | Riverpod | ^2.x | リアクティブ状態管理 |
| **ローカルDB** | drift | ^2.30 | SQLiteラッパー（Flutter Favorite） |
| **ファイル監視** | watcher | ^1.2 | ディレクトリ変更検知 |
| **システムトレイ** | tray_manager | ^0.5 | Windows/macOS/Linux対応 |
| **MSIX生成** | msix | ^3.16 | MS Store用パッケージング |
| **モノレポ** | melos | ^7.3 | パッケージ管理・スクリプト |
| **検索** | drift (FTS5) | - | 全文検索 |
  summary?: string;              // AI生成（将来）

  // Metadata
  createdAt: Date;
  updatedAt: Date;
  capturedAt: Date;

  // Organization
  tags: string[];
  color?: 'red' | 'orange' | 'yellow' | 'green' | 'blue' | 'purple';
  isPinned: boolean;
  isArchived: boolean;

  // Sync
  syncStatus: 'local' | 'synced' | 'pending';
}

interface Message {
  role: 'user' | 'assistant' | 'system';
  content: string;
  timestamp?: Date;
  model?: string;
}

```

### ローカル保存形式

```

~/.ai-memos/
├── memos/
│   ├── 2024-12-30-react-hooks-abc123.md
│   ├── 2024-12-30-api-design-def456.md
│   └── ...
├── index.json                   ← メタデータインデックス
└── config.json                  ← ユーザー設定

```

**Markdownテンプレート:**

```markdown
---
id: abc123
title: React Hooksの使い方
source:
  platform: copilot
  client: vscode
  sessionId: xxx
tags: [react, hooks]
color: blue
isPinned: false
isArchived: false
createdAt: 2024-12-30T10:00:00Z
capturedAt: 2024-12-30T10:05:00Z
---

## User
useEffectの正しい使い方を教えて

## Assistant
useEffectは...
```

---

## 🎨 UI設計

### Keep風 + Raycast風ハイブリッド

```
┌─────────────────────────────────────────────────────────────┐
│ 🔍 Search... (Ctrl+Shift+M)              [+] [⚙️]           │
├─────────────────────────────────────────────────────────────┤
│ 📌 Pinned                                                   │
│ ┌─────────┐ ┌─────────┐ ┌─────────┐                        │
│ │ 🟡 API  │ │ 🔵 React│ │ 🟢 Fix  │                        │
│ │ 設計    │ │ Hooks   │ │ CI/CD   │                        │
│ │ #design │ │ #react  │ │ #devops │                        │
│ └─────────┘ └─────────┘ └─────────┘                        │
├─────────────────────────────────────────────────────────────┤
│ Recent                                                      │
│ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐            │
│ │ Debug   │ │ AWS     │ │ GitHub  │ │ Docker  │            │
│ │ CORS    │ │ Lambda  │ │ Actions │ │ Compose │            │
│ └─────────┘ └─────────┘ └─────────┘ └─────────┘            │
└─────────────────────────────────────────────────────────────┘
```

### キーボード操作

| キー | 動作 |
|------|------|
| `Ctrl+Shift+M` | パネル表示/非表示 |
| `/` | 検索にフォーカス |
| `j` / `k` | カード移動 |
| `Enter` | カード開く |
| `p` | ピン留めトグル |
| `#` | タグ追加モード |
| `Esc` | 閉じる |

---

## 🗓️ 開発フェーズ

### Phase 1: デスクトップMVP（2-3週間）

> 目標: 自分が毎日使えるメインアプリを作る

**スコープ:**

- [ ] Melosモノレポセットアップ
- [ ] packages/core: AIMemo型、MemoRepository
- [ ] apps/desktop: Flutterプロジェクト作成
- [ ] apps/desktop: Copilot Chat Watcher (`watcher`パッケージ)
- [ ] apps/desktop: 重複検出 → 確認ダイアログ
- [ ] apps/desktop: Keep風UI (Flutter)
- [ ] apps/desktop: 基本検索 (drift FTS5)
- [ ] システムトレイ常駐 (`tray_manager`)
- [ ] MSIX生成テスト (`msix`パッケージ)

**技術スタック:**

- Flutter 3.x (Dart)
- Riverpod (状態管理)
- drift (ローカルDB)
- watcher (ファイル監視)
- tray_manager (システムトレイ)
- melos (モノレポ管理)

### Phase 2: VS Code拡張（+1週間）

> 目標: エディターでもメモが見れる

- [ ] apps/vscode: TypeScriptプロジェクト作成
- [ ] ~/.ai-memos/ を読み取って表示
- [ ] 編集機能（タグ、ピン留め）

### Phase 3: 改善（+1-2週間）

> 目標: 日常使いで不便な点を解消

- [ ] タグ機能強化
- [ ] 色ラベル
- [ ] アーカイブ
- [ ] Markdown表示改善（シンタックスハイライト）
- [ ] エクスポート（単体/一括）
- [ ] 設定画面
- [ ] Claude Desktop対応

### Phase 4: MS Store公開（+1週間）

> 目標: Microsoft Storeに公開

- [ ] msix設定の最適化
- [ ] Partner Center登録
- [ ] ストア審査対応
- [ ] 自動更新設定

### Phase 5: Chrome拡張（+2週間）

> 目標: Web AI対応

- [ ] apps/chrome: 拡張機能作成
- [ ] ChatGPT Web監視
- [ ] Claude Web監視
- [ ] Gemini監視
- [ ] ミニUI（ポップアップ）

### Phase 6: クラウド同期（+2-3週間）

> 目標: デバイス間同期

- [ ] Supabase設定
- [ ] 認証（Google/GitHub）
- [ ] 同期API
- [ ] オフライン対応（Conflict Resolution）

### Phase 7: 一般公開（+2週間）

> 目標: サービス化

- [ ] ランディングページ
- [ ] 課金システム（Stripe）
- [ ] デスクトップアプリ配布（Windows/Mac/Linux）
- [ ] VS Code Marketplace公開
- [ ] Chrome Web Store公開
- [ ] Mac App Store公開

### Phase 8: モバイル対応（継続）

- [ ] MCP Server対応
- [ ] モバイルアプリ (React Native)
- [ ] AI自動分類/タグ付け
- [ ] セマンティック検索
- [ ] チーム共有機能
- [ ] Flutter Mobile (iOS/Android)

---

## 💰 収益化モデル（将来）

```text
🆓 Free
├── ローカル保存（無制限）
├── VS Code / Chrome Extension
├── 検索/タグ機能
└── 3デバイスまで同期

💎 Pro ($5/月)
├── 無制限デバイス同期
├── モバイルアプリ
├── AI自動分類
├── セマンティック検索
└── MCP Server

🏢 Team ($12/月/人)
├── チーム共有ナレッジ
├── 管理コンソール
└── API アクセス
```

---

## 📍 Copilot Chat 保存場所（参考）

```text
Windows:
%APPDATA%\Code\User\workspaceStorage\<hash>\chatSessions\*.json

Mac:
~/Library/Application Support/Code/User/workspaceStorage/<hash>/chatSessions/*.json
```

```json
{
  "sessionId": "xxx",
  "customTitle": "タイトル",
  "creationDate": 1703912400000,
  "selectedModel": "gpt-4o",
  "requests": [
    {
      "message": { "text": "ユーザーの質問" },
      "response": [{ "value": "AIの回答" }]
    }
  ]
}
```

---

## 🚀 次のアクション

1. **Melosモノレポ作成** - `ai-memos/` をFlutter Melos構成で作成
2. **packages/core** - AIMemo Dartモデル、MemoRepository
3. **apps/desktop** - Flutter Desktopプロジェクト
4. **watcher実装** - Copilot Chatファイル監視
5. **自分で使う** - 毎日使いながら改善

---

## 📝 メモ

### 競合との差別化ポイント

- **SpecStory**: 無料だがVS Code専用、Markdown出力のみ
- **AI Memos**: マルチAI、マルチプラットフォーム、Keep風UI、MS Store対応

### 技術的な注意点

- VS Code Chat APIは非公開 → File Watcher方式を採用
- Flutter Desktop + watcher パッケージでファイル監視
- drift (SQLite) でローカル優先設計（オフラインでも動作）
- msix パッケージで簡単にMS Store公開可能

---

Last Updated: 2024-12-31
