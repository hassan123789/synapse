# Synapse - AI Memos

> あらゆるAIとの会話を自動保存し、いつでも検索・活用できるメモツール

## 🚀 クイックスタート

```bash
# 依存関係のインストール
melos bootstrap

# デスクトップアプリ起動
melos run:desktop

# Windowsビルド
melos build:windows
```

## 📁 プロジェクト構成

```
synapse/
├── apps/
│   └── desktop/          ← メインFlutter Desktopアプリ
├── packages/
│   ├── core/             ← 共通ロジック（Pure Dart）
│   └── ui/               ← 共通UIコンポーネント
├── melos.yaml            ← Melosスクリプト定義
└── pubspec.yaml          ← ワークスペース定義
```

## 🛠️ 技術スタック

| カテゴリ | パッケージ | 用途 |
|---------|-----------|------|
| **UI** | Flutter 3.x | クロスプラットフォームUI |
| **状態管理** | Riverpod | リアクティブ状態管理 |
| **ローカルDB** | drift | SQLite（Flutter Favorite） |
| **ファイル監視** | watcher | Copilot Chat等の自動検知 |
| **システムトレイ** | tray_manager | 常駐アプリ |
| **MSIX** | msix | MS Store用パッケージング |

## 📋 Melosコマンド

| コマンド | 説明 |
|---------|------|
| `melos bootstrap` | 依存関係のインストール |
| `melos run:desktop` | デスクトップアプリ起動 |
| `melos build:windows` | Windowsビルド |
| `melos msix` | MSIXパッケージ作成 |
| `melos analyze` | 静的解析 |
| `melos test` | 全テスト実行 |
| `melos gen` | コード生成 (build_runner) |

## 📝 ライセンス

MIT
