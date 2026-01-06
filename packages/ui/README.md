# Synapse UI - 世界最高水準 Design System

## 📋 概要

Synapse UI は、2026 年の世界基準に基づいた Flutter UI ライブラリです。

### 準拠規格

| 規格                    | 対応                                             |
| ----------------------- | ------------------------------------------------ |
| **Dieter Rams 10 原則** | ✅ "Good design is as little design as possible" |
| **Apple HIG**           | ✅ Clarity, Consistency, Deference, Depth        |
| **Material Design 3**   | ✅ Expressive, Personal, Dynamic                 |
| **WCAG 2.2 AA**         | ✅ 4.5:1 コントラスト比                          |
| **WCAG 2.2 AAA**        | ✅ 7:1 コントラスト比（HighContrast テーマ）     |
| **reduce-motion**       | ✅ アニメーション無効化対応                      |

## 🎨 カラーパレット

### Primary: Indigo (`#6366F1`)

- **根拠**: LinkedIn/Tailwind 研究「Indigo = AI 生成サイトで最も採用される色 → 信頼 + イノベーション」
- **心理効果**: 信頼、安定、知性
- **使用例**: PayPal, Facebook, Linear

### Secondary: Violet (`#8B5CF6`)

- **根拠**: Blue-Purple グラデーションは 2026 年トレンド
- **心理効果**: 創造性、プレミアム感

### Accent: Teal (`#14B8A6`)

- **根拠**: Notion/Slack 風、集中促進効果
- **心理効果**: 落ち着き、信頼、自然

## 🧱 Design Tokens

### 3 層構造

```
Layer 1: Primitive (基礎色)
    ↓
Layer 2: Semantic (意味色)
    ↓
Layer 3: Component (コンポーネント色)
```

### ファイル構成

| ファイル                 | 内容                                      |
| ------------------------ | ----------------------------------------- |
| `tokens/colors.dart`     | カラーパレット（Light/Dark/HighContrast） |
| `tokens/typography.dart` | フォント（Inter + Noto Sans JP）          |
| `tokens/spacing.dart`    | スペーシング（4/8px グリッド）            |
| `tokens/radius.dart`     | 角丸                                      |
| `tokens/shadows.dart`    | シャドウ/エレベーション                   |
| `tokens/motion.dart`     | アニメーション                            |

## 🧩 コンポーネント

### Core Widgets

| Widget              | 説明           | 特徴                                         |
| ------------------- | -------------- | -------------------------------------------- |
| `SynapseButton`     | ボタン         | 4 スタイル、ハプティック、アクセシビリティ   |
| `AnimatedPressable` | タップ可能領域 | マイクロインタラクション、reduce-motion 対応 |
| `GlassContainer`    | Glassmorphism  | 2025-2026 トレンド、パフォーマンス最適化     |
| `EmptyState`        | 空状態         | 世界基準 UX、次アクション誘導                |
| `SynapseToast`      | 通知           | Material 3 準拠、ハプティック                |
| `SkeletonLoader`    | ローディング   | Shimmer 効果、reduce-motion 対応             |

### 使用例

```dart
// ボタン
SynapseButton.primary(
  label: '保存',
  onPressed: () => save(),
);

SynapseButton.secondary(
  label: 'キャンセル',
  onPressed: () => Navigator.pop(context),
);

// Glassmorphism
GlassContainer(
  padding: EdgeInsets.all(SynapseSpacing.md),
  child: Text('Frosted Glass Effect'),
);

// Empty State
EmptyState(
  icon: Icons.inbox_outlined,
  title: 'メモがありません',
  description: 'AIとの会話を始めると、ここにメモが表示されます。',
  actionLabel: '会話を始める',
  onAction: () => startChat(),
);

// Toast
SynapseToast.success(context, 'メモが保存されました');
SynapseToast.error(context, 'エラーが発生しました');
```

## ⚡ モーション

### 60:30:10 ルール

- **60%**: ニュートラル（背景、サーフェス）
- **30%**: セカンダリ（テキスト、ボーダー）
- **10%**: アクセント（CTA、フォーカス）

### アニメーション時間

| 用途                   | 時間      |
| ---------------------- | --------- |
| マイクロフィードバック | 50ms      |
| ボタン押下             | 100ms     |
| ホバー                 | 150ms     |
| UI 遷移                | 200ms     |
| ページ遷移             | 300ms     |
| モーダル               | 400-500ms |

## ♿ アクセシビリティ

### タッチターゲット

- **最小サイズ**: 48dp（Material 3 / Apple HIG 準拠）
- `SynapseTheme.minTouchTargetSize = 48`

### コントラスト比

- **AA 標準**: 4.5:1（通常テキスト）
- **AA 大文字**: 3:1（大きなテキスト）
- **AAA**: 7:1（HighContrast テーマ）

### reduce-motion

全てのアニメーションは `MediaQuery.of(context).disableAnimations` を確認し、無効化時は静的表示に切り替わります。

## 📁 Export

```dart
// 全てを一括インポート
import 'package:synapse_ui/synapse_ui.dart';

// または個別に
import 'package:synapse_ui/src/theme/synapse_theme.dart';
import 'package:synapse_ui/src/theme/tokens/tokens.dart';
import 'package:synapse_ui/src/widgets/synapse_button.dart';
```

## 🔧 テーマ適用

```dart
MaterialApp(
  theme: SynapseTheme.light(),
  darkTheme: SynapseTheme.dark(),
  highContrastTheme: SynapseTheme.highContrast(),
  themeMode: ThemeMode.system,
  // ...
);
```

## 📚 参考資料

- [Material Design 3](https://m3.material.io/)
- [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [WCAG 2.2](https://www.w3.org/TR/WCAG22/)
- [Tailwind CSS Colors](https://tailwindcss.com/docs/customizing-colors)
- [WebOsmotic - Modern App Colors 2026](https://webosmotic.com/blog/modern-app-colors/)
