# Synapse Web

Flutter Web版のSynapseアプリケーション。AIとの会話をGoogle Driveで同期・管理します。

## 🚀 ビルドと実行

### 開発モード

```bash
flutter run -d chrome --web-port 5555
```

### 本番ビルド（通常）

```bash
flutter build web
```

### 本番ビルド（WebAssembly - 推奨）

```bash
flutter build web --wasm
```

> **Note**: `--wasm`フラグでskwasmレンダラーを使用し、最高のパフォーマンスを実現。
> 対応ブラウザ: Chrome 119+, Edge 119+, Firefox 120+

---

## 📊 パフォーマンス最適化（実装済み）

### Riverpod ベストプラクティス

| 最適化 | 実装場所 | 効果 |
|--------|----------|------|
| `ProviderObserver` | main.dart | デバッグ時の状態変更ログ |
| `autoDispose` + `keepAlive` | memo_providers.dart | メモリ効率とキャッシュの両立 |
| バッチ保存 `saveAll()` | google_drive_providers.dart | 同期時のリビルドをN回→1回に |
| デバウンス付き同期 | SyncStateNotifier | 連続クリック防止、サーバー負荷軽減 |

### Flutter UI ベストプラクティス

| 最適化 | 実装場所 | 効果 |
|--------|----------|------|
| `RepaintBoundary` | MemoCard | 個別カードの再描画分離 |
| `const` constructor | 全ウィジェット | リビルド時の再生成防止 |
| `SliverChildBuilderDelegate` | home_screen.dart | 遅延描画（画面内のみ） |
| `cacheExtent: 500` | home_screen.dart | スムーズスクロール |

---

## ✨ UX最適化（実装済み）

### ローディング・エラーハンドリング

| 機能 | 実装場所 | 説明 |
|------|----------|------|
| グローバルエラーハンドリング | main.dart | `FlutterError.onError` + `PlatformDispatcher.onError` |
| カスタムエラー画面 | `_AppErrorWidget` | 赤いエラー画面→ユーザーフレンドリーなUI |
| プログレスバー付きローディング | index.html | 段階表示 (0%→30%→60%→100%) |
| スケルトンローダー | skeleton_loader.dart | シマー効果で体感速度向上 |
| エラーリカバリUI | home_screen.dart | リトライボタン付きエラー状態 |
| 空状態CTA | home_screen.dart | インポート/設定への明確な導線 |

### Core Web Vitals 最適化

| 指標 | 対策 | 実装場所 |
|------|------|----------|
| **LCP** (< 2.5s) | `<link rel="preload">` アイコン、`fetchpriority="high"` | index.html |
| **CLS** (< 0.1) | `min-height` 固定、スケルトンローダー | index.html, skeleton_loader.dart |
| **INP** (< 200ms) | `RepaintBoundary`、デバウンス | MemoCard, SyncStateNotifier |
| **TTFB** | `<link rel="preconnect">` Google APIs | index.html |

### アクセシビリティ (WCAG 2.1)

| 対応 | 実装場所 | 詳細 |
|------|----------|------|
| スクリーンリーダー | memo_card.dart | `Semantics`ウィジェットで説明ラベル |
| タップターゲット | memo_card.dart | 最小44×44px (WCAG基準) |
| ARIA属性 | index.html | `role="status"`, `aria-label` |
| コントラスト比 | synapse_theme.dart | 4.5:1以上 (AA準拠) |

---

## 🔐 Google Sign-In 設定

1. [Google Cloud Console](https://console.cloud.google.com/) でOAuth 2.0クライアントIDを作成
2. `web/index.html`に追加：

```html
<meta name="google-signin-client_id" content="YOUR_CLIENT_ID.apps.googleusercontent.com">
```

3. 承認済みJavaScript生成元に `http://localhost:5555` を追加

---

## 📁 プロジェクト構造

```
lib/
├── main.dart                 # エントリポイント + グローバルエラーハンドリング
├── providers/
│   ├── memo_providers.dart   # メモ関連Provider（autoDispose対応）
│   ├── google_drive_providers.dart  # 認証・同期・状態管理
│   └── settings_providers.dart
├── features/
│   ├── home/                 # ホーム画面（スケルトン・エラー・空状態）
│   ├── memo_detail/          # メモ詳細画面
│   ├── settings/             # 設定画面
│   └── import/               # インポート機能
└── data/
    ├── database/             # Drift (SQLite for Web)
    └── repositories/         # データアクセス層

packages/ui/lib/src/widgets/
├── skeleton_loader.dart      # スケルトンローダー（シマー効果）
└── memo_card.dart            # Semantics対応メモカード

web/
├── index.html                # プログレスバー・Core Web Vitals最適化
└── flutter_bootstrap.js      # カスタムFlutter初期化
```

---

## 📚 参考資料

- [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
- [Core Web Vitals](https://web.dev/articles/vitals)
- [Flutter Accessibility](https://docs.flutter.dev/accessibility-and-localization/accessibility)
- [Riverpod Data Caching and Lifecycle](https://codewithandrea.com/articles/flutter-riverpod-data-caching-providers-lifecycle/)
- [Flutter Web Renderers](https://docs.flutter.dev/platform-integration/web/renderers)
