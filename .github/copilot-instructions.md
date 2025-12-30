# AI Memos - Copilot Instructions

## プロジェクト概要

「AI Memos」は、AIとの会話を自動保存し検索・活用できるGoogle Keep風メモツール。Flutter Desktop + Melosモノレポ構成で開発。

## アーキテクチャ

### モノレポ構成 (Melos 7.x)

```
ai-memos/
├── apps/
│   ├── desktop/      ← メインアプリ (Flutter Desktop)
│   ├── vscode/       ← VS Code拡張 (TypeScript)
│   └── mobile/       ← Flutter Mobile (将来)
├── packages/
│   ├── core/         ← 共通ロジック (Pure Dart) - models, services, repositories
│   └── ui/           ← 共通UIコンポーネント (Flutter widgets)
├── pubspec.yaml      ← Melos workspace定義
└── melos.yaml        ← スクリプト定義
```

### 技術スタック

| 用途 | パッケージ |
|------|-----------|
| 状態管理 | Riverpod 2.x |
| ローカルDB | drift (SQLite, FTS5全文検索) |
| ファイル監視 | watcher |
| システムトレイ | tray_manager |
| MSIXパッケージ | msix |
| モノレポ管理 | melos |

## 開発規約

### パッケージ分離

- **packages/core**: Pure Dartのみ。Flutterに依存しない（モデル、サービス、リポジトリ）
- **packages/ui**: 共通Flutterウィジェット（MemoCard, SearchBar, CardGrid）
- **apps/**: アプリ固有の実装のみ

### データモデル

メモの保存形式は `~/.ai-memos/` 配下のMarkdown + YAML frontmatter:

```markdown
---
id: abc123
title: React Hooksの使い方
source:
  platform: copilot
  client: vscode
tags: [react, hooks]
color: blue
---
## User
質問内容

## Assistant
回答内容
```

### Copilot Chat監視パス

```
Windows: %APPDATA%\Code\User\workspaceStorage\<hash>\chatSessions\*.json
Mac: ~/Library/Application Support/Code/User/workspaceStorage/<hash>/chatSessions/*.json
```

## よく使うコマンド

```bash
# Melos初期化・依存解決
melos bootstrap

# 全パッケージのテスト
melos run test

# デスクトップアプリ実行
cd apps/desktop && flutter run -d windows

# MSIXビルド
flutter pub run msix:create
```

## 実装パターン

### ファイル監視 (watcher)

```dart
import 'package:watcher/watcher.dart';

final watcher = DirectoryWatcher(copilotChatPath);
watcher.events.listen((event) {
  if (event.type == ChangeType.MODIFY) {
    // JSONパース → AIMemoに変換 → Repository保存
  }
});
```

### 重複検出

新規メモ取り込み時は必ず重複チェックし、重複時は確認ダイアログを表示する。

## 注意事項

- VS Code Chat APIは非公開 → File Watcher方式を採用
- ローカル優先設計（drift/SQLite）でオフライン動作を保証
- MS Store公開のためMSIXパッケージング必須（Tauri非採用の理由）
