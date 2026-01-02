# Synapse ログレベルガイドライン

このドキュメントでは、Synapse プロジェクトにおけるログレベルの使用基準を定義します。
一貫性のあるログ出力により、デバッグ効率と運用監視の品質を向上させます。

## ログレベル一覧

| レベル  | 優先度 | 本番環境 | 用途                           |
| ------- | ------ | -------- | ------------------------------ |
| TRACE   | 0      | ❌       | 超詳細トレース（関数の入出力） |
| DEBUG   | 1      | ❌       | 開発時デバッグ情報             |
| INFO    | 2      | ✅       | 通常イベント記録               |
| WARNING | 3      | ✅       | 潜在的問題の警告               |
| ERROR   | 4      | ✅       | 回復可能なエラー               |
| FATAL   | 5      | ✅       | 致命的エラー（アプリ停止）     |

---

## TRACE（トレース）

**目的**: コード実行パスの詳細追跡。アルゴリズムの中間状態を確認。

**使用場面**:

- 関数/メソッドの入口・出口
- ループ内の各イテレーション状態
- 中間計算結果
- 条件分岐のどちらに入ったか

**具体例**:

```dart
// ✅ 良い例
_log.trace('Entering parseCopilotChat', data: {'filePath': filePath});
_log.trace('Processing request', data: {'index': i, 'total': requests.length});
_log.trace('Exiting parseCopilotChat', data: {'messageCount': messages.length});

// ❌ 悪い例（INFO相当の情報をTRACEで出力）
_log.trace('Application started'); // → INFOを使うべき
```

**注意事項**:

- 開発環境専用。本番では無効化
- 大量のログを生成するため、パフォーマンスに影響
- 短時間のデバッグセッションでのみ有効化

---

## DEBUG（デバッグ）

**目的**: 開発者が問題を特定するための詳細情報。

**使用場面**:

- DB クエリの詳細と実行時間
- API リクエスト/レスポンスの内容
- 設定値の確認
- 処理時間の計測結果
- パース処理の中間結果

**具体例**:

```dart
// ✅ 良い例
_log.debug('Query executed', data: {
  'table': 'memos',
  'rowCount': 42,
  'duration_ms': 15,
});

_log.debug('Parsed session', data: {
  'sessionId': session.id,
  'messages': messages.length,
});

// measureAsync を使った自動計測（推奨）
final result = await _log.measureAsync('fetchAllMemos', () => repository.getAll());

// ❌ 悪い例（機密情報を含む）
_log.debug('User credentials', data: {'password': password}); // 絶対NG
```

**注意事項**:

- 本番環境ではデフォルト無効（WARNING 以上のみ出力）
- 機密情報（パスワード、トークン）は絶対に含めない
- `measureAsync` で処理時間を自動記録することを推奨

---

## INFO（情報）

**目的**: システムの正常動作を確認するための重要イベント記録。

**使用場面**:

- アプリケーション起動/終了
- サービスの初期化完了
- ユーザー操作の完了（メモ保存、エクスポート）
- スケジュールタスクの実行
- 状態変更（同期開始/完了）

**具体例**:

```dart
// ✅ 良い例
_log.info('Application started', data: {'version': appVersion});
_log.info('Database initialized', data: {'path': dbPath});
_log.info('Memo saved', data: {'id': memo.id, 'title': memo.title});
_log.info('Export completed', data: {'format': 'markdown', 'count': 10});
_log.info('Sync started');
_log.info('Sync completed', data: {'uploaded': 5, 'downloaded': 3});

// ❌ 悪い例（頻繁すぎる情報）
_log.info('Building widget'); // → 毎フレーム呼ばれる処理はログ不要
_log.info('Mouse moved'); // → 過剰なログ
```

**注意事項**:

- 本番環境のデフォルト出力レベル
- ビジネス上重要なイベントに限定
- 過剰なログはノイズになる

---

## WARNING（警告）

**目的**: 問題の予兆を検知。すぐに対処は不要だが監視が必要。

**使用場面**:

- パース失敗（個別ファイルのスキップ）
- リソース使用率が閾値に近づいた
- 非推奨機能の使用
- リトライ可能なエラー
- 設定値が非推奨または異常

**具体例**:

```dart
// ✅ 良い例
_log.warning('Failed to parse session, skipping', data: {
  'filePath': filePath,
  'reason': 'Invalid JSON structure',
});

_log.warning('Retry attempt', data: {
  'attempt': 2,
  'maxRetries': 3,
  'operation': 'syncMemo',
});

_log.warning('Disk usage high', data: {
  'usagePercent': 85,
  'threshold': 80,
});

// ❌ 悪い例（ERRORレベル相当）
_log.warning('Database connection lost'); // → ERRORを使うべき
```

**注意事項**:

- 自動リカバリー可能な問題に使用
- エラーカウントの監視に活用
- 頻発する場合は ERROR への昇格を検討

---

## ERROR（エラー）

**目的**: 操作の失敗を記録。アプリは動作継続可能だが機能は制限される。

**使用場面**:

- DB 操作の失敗
- ファイル I/O エラー
- ネットワークエラー（リトライ失敗後）
- 予期しない例外のキャッチ
- 必須リソースの読み込み失敗

**具体例**:

```dart
// ✅ 良い例
try {
  await database.insert(memo);
} catch (e, st) {
  _log.error('Failed to save memo', error: e, stackTrace: st, data: {
    'memoId': memo.id,
  });
  // ユーザーにエラー通知
}

_log.error('Network request failed', error: e, stackTrace: st, data: {
  'endpoint': '/api/sync',
  'statusCode': response.statusCode,
});

// ❌ 悪い例（スタックトレース欠落）
_log.error('Something went wrong'); // → error と stackTrace を含めるべき
```

**注意事項**:

- **必ず `error` と `stackTrace` を含める**
- ユーザーへの通知も検討
- エラー監視システムでアラート対象にする

---

## FATAL（致命的エラー）

**目的**: アプリケーションが継続不可能な重大エラー。

**使用場面**:

- 必須設定ファイルの欠落
- データベース接続の完全な失敗
- メモリ/ディスク不足
- セキュリティ違反の検出
- クラッシュ直前の記録

**具体例**:

```dart
// ✅ 良い例
try {
  await database.open();
} catch (e, st) {
  _log.fatal('Database initialization failed, app cannot continue',
    error: e,
    stackTrace: st,
    data: {'dbPath': dbPath},
  );
  exit(1); // または適切なシャットダウン処理
}

_log.fatal('Critical security violation detected', data: {
  'type': 'unauthorized_access',
  'resource': '/admin',
});

// ❌ 悪い例（回復可能なエラーにFATAL使用）
_log.fatal('File not found'); // → ERROR または WARNING を使うべき
```

**注意事項**:

- 即座にアラート通知を設定
- アプリ終了前のクリーンアップを考慮
- 本当にアプリ継続不可能な場合のみ使用

---

## カテゴリの使い分け

```dart
// アプリライフサイクル
final _log = Logger.app('MainApp');

// データベース操作
final _log = Logger.db('MemoRepository');

// チャットログパース
final _log = Logger.parser('CopilotParser');

// ファイル監視
final _log = Logger.watcher('ChatWatcher');

// UI操作
final _log = Logger.ui('HomeScreen');

// エクスポート処理
final _log = Logger.export('MarkdownExporter');
```

---

## 環境別設定

| 環境            | 最小レベル | 出力先         |
| --------------- | ---------- | -------------- |
| 開発（debug）   | DEBUG      | Console        |
| テスト          | WARNING    | Memory         |
| 本番（release） | WARNING    | Console + File |

```dart
// 初期化例
await LogService.instance.init(
  minLevel: kDebugMode ? LogLevel.debug : LogLevel.warning,
);

// ファイル出力追加（本番向け）
if (!kDebugMode) {
  await LogService.instance.addOutput(
    FileOutput(directoryPath: logDirectory),
  );
}
```

---

## ベストプラクティス

### DO ✅

1. **構造化データを活用**

   ```dart
   _log.info('Memo updated', data: {
     'id': memo.id,
     'changedFields': ['title', 'tags'],
   });
   ```

2. **処理時間は measureAsync を使用**

   ```dart
   final result = await _log.measureAsync('syncMemos', () => syncService.sync());
   ```

3. **エラーには必ずスタックトレースを含める**

   ```dart
   _log.error('Operation failed', error: e, stackTrace: st);
   ```

4. **適切なカテゴリを選択**
   ```dart
   final _log = Logger.db('MemoRepository'); // DBカテゴリを明示
   ```

### DON'T ❌

1. **機密情報をログに含めない**

   ```dart
   // NG
   _log.debug('Auth token: $token');
   ```

2. **頻繁すぎるログを避ける**

   ```dart
   // NG - UIビルド毎に呼ばれる
   @override
   Widget build(BuildContext context) {
     _log.info('Building widget'); // 毎フレーム出力される
   }
   ```

3. **ログレベルを適当に選ばない**
   ```dart
   // NG - 致命的でないエラーにFATAL
   _log.fatal('User canceled operation');
   ```

---

## 参考: レベル選択フローチャート

```
問題が発生した？
├─ No → INFO（正常イベント記録）
└─ Yes
    └─ アプリは動作継続可能？
        ├─ No → FATAL（即座にシャットダウン）
        └─ Yes
            └─ 機能が制限される？
                ├─ Yes → ERROR
                └─ No → WARNING（監視対象）
```

デバッグ時の詳細情報が必要？
├─ Yes
│ └─ 関数の入出力レベル？
│ ├─ Yes → TRACE
│ └─ No → DEBUG
└─ No → INFO 以上を使用
