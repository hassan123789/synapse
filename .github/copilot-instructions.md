# Synapse AI Coding Agent Instructions

## プロジェクト概要

Synapse は AI との会話を自動収集・整理するツールです。**Melos ベースのモノレポ**で、Desktop (Windows) と Web の 2 プラットフォームを共通 packages で共有しています。

```
apps/desktop/  → Windows MSIX アプリ（ファイル監視、システムトレイ）
apps/web/      → PWA（ブラウザ内 SQLite via WASM）
packages/core/ → Pure Dart（モデル、サービス、ロギング）- Flutter 非依存
packages/ui/   → 共通 Flutter ウィジェット（テーマ、MemoCard など）
```

## 必須ワークフロー

```bash
# 初回セットアップ
flutter pub get

# コード生成（freezed, drift, riverpod_generator）- 編集後は必ず実行
dart run build_runner build --delete-conflicting-outputs

# 実行
cd apps/desktop && flutter run -d windows   # Windows デスクトップ
cd apps/web && flutter run -d chrome        # Chrome ブラウザ

# ビルド & パッケージング
cd apps/desktop && flutter build windows --release
cd apps/desktop && dart run msix:create     # MS Store 用 MSIX 作成
```

## アーキテクチャパターン

### データフロー

```
ファイル/インポート → Parser → Repository → Drift DB
                                    ↓
              UI ← Riverpod Provider (StreamProvider) ← Stream
```

### Riverpod Provider 規約

- **StreamProvider**: リアルタイム更新 (`memosStreamProvider`)
- **FutureProvider**: 単発データ取得
- **Notifier**: 状態変更ロジック（例: `SearchQueryNotifier` で debounce 実装）

```dart
// 例: packages/core から export されるモデルを使用
final memosStreamProvider = StreamProvider<List<AIMemo>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.watchAllMemos();
});
```

### Repository パターン

`packages/core` で抽象インターフェース定義 → 各 app で Drift 実装を提供:

- [packages/core/lib/src/repositories/memo_repository.dart](packages/core/lib/src/repositories/memo_repository.dart) - 抽象定義
- `apps/desktop/lib/data/repositories/drift_memo_repository.dart` - Desktop 実装

### Freezed モデル規約

```dart
// 必須: part ファイル宣言
part 'ai_memo.freezed.dart';
part 'ai_memo.g.dart';

@freezed
abstract class AIMemo with _$AIMemo {
  const factory AIMemo({
    required String id,
    @Default(false) bool isPinned,
  }) = _AIMemo;

  factory AIMemo.fromJson(Map<String, dynamic> json) => _$AIMemoFromJson(json);
}
```

## コーディング規約

### Lint

`very_good_analysis` 使用（Flutter エコシステム最厳格）。生成ファイルは除外済み:

- `**/*.g.dart`, `**/*.freezed.dart`

### ロギング

`packages/core` の Logger を使用。カテゴリ付きで構造化:

```dart
final _logger = Logger('MemoProviders', category: LogCategory.general);

// 推奨: 構造化データと計測
_logger.debug('Query executed', data: {'rowCount': 42, 'durationMs': 15});
final result = await _logger.measureAsync('fetchMemos', () => repo.getAll());
```

詳細は [packages/core/docs/LOGGING_GUIDELINES.md](packages/core/docs/LOGGING_GUIDELINES.md) 参照。

### UI / アクセシビリティ

- **タッチターゲット**: 最小 48x48dp（`SynapseTheme.minTouchTargetSize`）
- **テーマ**: Light / Dark / HighContrast（Windows 設定連動）
- **Semantics**: 全ウィジェットにスクリーンリーダー対応

## Desktop 版固有

Windows 固有パッケージ:

| 機能             | パッケージ                |
| ---------------- | ------------------------- |
| ウィンドウ管理   | `window_manager`          |
| システムトレイ   | `tray_manager`            |
| 単一インスタンス | `windows_single_instance` |
| 自動起動         | `launch_at_startup`       |
| 通知             | `local_notifier`          |

詳細は [docs/windows-best-practices.md](docs/windows-best-practices.md) 参照。

## Web 版固有

- **Drift WASM**: ブラウザ内 SQLite（`web/drift_worker.js` 必須）
- **Google Sign-In**: `google_sign_in_web` 使用

## テスト

### ローカル実行

```bash
# ターミナル経由
cd packages/core && flutter test --coverage
cd packages/ui && flutter test

# VS Code 統合テスト（推奨）
# Testing サイドバー → Run All Tests
# または Ctrl+Shift+P → "Test: Run All Tests"
```

### カバレッジ目標

- **ビジネスロジック**: 80-90%
- **モデル**: 70-80%
- **UI**: 60-70%

### プッシュ前の CI 検証（必須）

CI が失敗しないよう、プッシュ前に以下を実行:

```powershell
# 1. フォーマットチェック（自動修正）
dart format .

# 2. 静的解析
flutter analyze

# 3. 全パッケージのテスト
cd packages/core; flutter test; cd ../ui; flutter test; cd ../../apps/desktop; flutter test; cd ../web; flutter test

# ワンライナー（PowerShell）
dart format . ; flutter analyze ; cd packages/core; flutter test; cd ../ui; flutter test; cd ..
```

### CI ワークフロー概要

`.github/workflows/ci.yml` で以下を自動実行:

| ジョブ          | 内容                           | 実行環境        |
| --------------- | ------------------------------ | --------------- |
| `analyze`       | Lint + Format チェック         | ubuntu-latest   |
| `test-core`     | packages/core テスト + Coverage| ubuntu-latest   |
| `test-ui`       | packages/ui テスト             | ubuntu-latest   |
| `test-desktop`  | apps/desktop テスト            | windows-latest  |
| `test-web`      | apps/web テスト                | ubuntu-latest   |
| `build-windows` | Windows ビルド（main のみ）    | windows-latest  |
| `build-web`     | Web ビルド（main のみ）        | ubuntu-latest   |

## 重要なファイル

- [packages/core/lib/synapse_core.dart](packages/core/lib/synapse_core.dart) - コアライブラリの export
- [apps/desktop/lib/providers/memo_providers.dart](apps/desktop/lib/providers/memo_providers.dart) - Provider 構成例
- [packages/core/lib/src/models/ai_memo.dart](packages/core/lib/src/models/ai_memo.dart) - メインモデル
