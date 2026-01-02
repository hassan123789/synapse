# Contributing to Synapse

ご貢献に感謝します！このドキュメントでは開発ワークフローについて説明します。

## 開発環境セットアップ

### 必要条件

- Flutter SDK 3.10+
- Dart 3.10+
- Git

### セットアップ

```bash
# リポジトリをクローン
git clone https://github.com/your-username/synapse.git
cd synapse

# 依存関係をインストール
flutter pub get
```

## 開発ワークフロー

### ブランチ戦略

- `main` - 本番リリース用
- `develop` - 開発ブランチ
- `feature/*` - 新機能開発
- `fix/*` - バグ修正

### コード品質

このプロジェクトは **very_good_analysis** を使用しています（Flutter エコシステムで最も厳格な lint ルール）。

```bash
# 静的解析
flutter analyze

# フォーマットチェック
flutter format --set-exit-if-changed .

# テスト実行
flutter test
```

### テスト

テストは必須です。以下のカバレッジガイドラインに従ってください：

| 対象                          | 目標カバレッジ |
| ----------------------------- | -------------- |
| ビジネスロジック（services/） | 80-90%         |
| モデル（models/）             | 70-80%         |
| UI ウィジェット               | 60-70%         |

```bash
# カバレッジ付きテスト
cd packages/core
flutter test --coverage

# カバレッジレポート生成（lcov必須）
genhtml coverage/lcov.info -o coverage/html
```

### コミットメッセージ

[Conventional Commits](https://www.conventionalcommits.org/) に従ってください：

```
feat: 新機能を追加
fix: バグ修正
docs: ドキュメントのみの変更
style: コードの意味に影響しない変更（空白、フォーマット等）
refactor: バグ修正でも機能追加でもないコード変更
test: テストの追加・修正
chore: ビルドプロセスやツールの変更
```

### Pull Request

1. `develop` から新しいブランチを作成
2. 変更を実装
3. テストを追加・更新
4. `flutter analyze` と `flutter test` をパス
5. PR を作成

## プロジェクト構造

```
synapse/
├── apps/
│   ├── desktop/     ← Windows デスクトップアプリ
│   └── web/         ← Web アプリ
├── packages/
│   ├── core/        ← Pure Dart ビジネスロジック
│   └── ui/          ← 共通UIウィジェット
├── docs/            ← ドキュメント
└── analysis_options.yaml ← Lint設定
```

### パッケージ責務

- **packages/core**: Flutter に依存しない Pure Dart コード（モデル、サービス、リポジトリ）
- **packages/ui**: 再利用可能な Flutter ウィジェット
- **apps/**: アプリ固有の実装のみ

## 問題報告

Issue を作成する際は以下の情報を含めてください：

- 再現手順
- 期待される動作
- 実際の動作
- 環境情報（OS、Flutter バージョン等）
