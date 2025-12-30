# Flutter Windows デスクトップアプリ 包括的ベストプラクティス 2024-2025

> **調査ソース**: Flutter公式ドキュメント、pub.dev、Microsoft Learn、LeanFlutter
> **最終更新**: 2024年12月

---

## 📖 目次

1. [定義と概要](#1-定義と概要)
2. [ウィンドウ管理](#2-ウィンドウ管理)
3. [システム統合](#3-システム統合)
4. [UIデザイン](#4-uiデザイン)
5. [パフォーマンス最適化](#5-パフォーマンス最適化)
6. [パッケージング・配布](#6-パッケージング配布)
7. [推奨パッケージ比較表](#7-推奨パッケージ比較表)
8. [実装例](#8-実装例)

---

## 1. 定義と概要

### Flutter Windowsアプリとは

FlutterでWindowsネイティブアプリを構築する際、以下の技術スタックが使用される：

| 項目 | 技術 |
|------|------|
| ホストアプリ | C++ (Win32 API) |
| レンダリング | Skia / Impeller (今後) |
| FFI | `dart:ffi` でWin32 API呼び出し |
| パッケージング | MSIX / Inno Setup / WiX |

### 主要な考慮事項

1. **ウィンドウ管理**: サイズ、位置、タイトルバー
2. **システム統合**: トレイ、通知、自動起動
3. **UIガイドライン**: Fluent Design準拠 or Material
4. **パフォーマンス**: 60fps維持、メモリ管理
5. **配布**: Microsoft Store or 自己ホスト

---

## 2. ウィンドウ管理

### 推奨パッケージ: `window_manager` 0.5.1

**出典**: [pub.dev/packages/window_manager](https://pub.dev/packages/window_manager) (1.07k likes, 217k downloads)

```dart
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = WindowOptions(
    size: Size(1280, 720),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden, // カスタムタイトルバー用
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(MyApp());
}
```

### ウィンドウイベントリスニング

```dart
class _HomePageState extends State<HomePage> with WindowListener {
  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowClose() async {
    // 閉じる前に確認ダイアログを表示
    bool isPreventClose = await windowManager.isPreventClose();
    if (isPreventClose) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('終了しますか？'),
          actions: [
            TextButton(
              child: Text('いいえ'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text('はい'),
              onPressed: () async {
                Navigator.of(context).pop();
                await windowManager.destroy();
              },
            ),
          ],
        ),
      );
    }
  }

  @override
  void onWindowFocus() {
    setState(() {}); // 再描画をトリガー
  }
}
```

### 起動時にウィンドウを隠す（スプラッシュ回避）

**Windows**: `windows/runner/flutter_window.cpp` を編集：

```diff
flutter_controller_->engine()->SetNextFrameCallback([&]() {
-   this->Show();
+   // Show()を削除して、Dartからwindow.show()を呼ぶ
});
```

---

## 3. システム統合

### 3.1 システムトレイ: `tray_manager`

**出典**: [pub.dev/packages/tray_manager](https://pub.dev/packages/tray_manager)

```dart
import 'package:tray_manager/tray_manager.dart';

Future<void> initTray() async {
  await trayManager.setIcon(
    Platform.isWindows
        ? 'assets/app_icon.ico'
        : 'assets/app_icon.png',
  );

  Menu menu = Menu(
    items: [
      MenuItem(key: 'show', label: '表示'),
      MenuItem.separator(),
      MenuItem(key: 'exit', label: '終了'),
    ],
  );
  await trayManager.setContextMenu(menu);
}
```

### 3.2 自動起動: `launch_at_startup` 0.5.1

**出典**: [pub.dev/packages/launch_at_startup](https://pub.dev/packages/launch_at_startup)

```dart
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  PackageInfo packageInfo = await PackageInfo.fromPlatform();

  launchAtStartup.setup(
    appName: packageInfo.appName,
    appPath: Platform.resolvedExecutable,
    // MSIXの場合はpackageNameも設定
    packageName: 'com.example.myapp',
  );

  // 有効化/無効化
  await launchAtStartup.enable();
  // await launchAtStartup.disable();

  bool isEnabled = await launchAtStartup.isEnabled();
}
```

### 3.3 シングルインスタンス: `windows_single_instance`

**出典**: [pub.dev/packages/windows_single_instance](https://pub.dev/packages/windows_single_instance)

```dart
import 'package:windows_single_instance/windows_single_instance.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  await WindowsSingleInstance.ensureSingleInstance(
    args,
    "synapse_unique_identifier",
    onSecondWindow: (args) {
      // 2回目の起動時に呼ばれる
      // 既存ウィンドウをフォアグラウンドに
      windowManager.focus();
    },
  );

  runApp(MyApp());
}
```

### 3.4 ローカル通知: `local_notifier`

**出典**: [pub.dev/packages/local_notifier](https://pub.dev/packages/local_notifier)

```dart
import 'package:local_notifier/local_notifier.dart';

Future<void> showNotification() async {
  await localNotifier.setup(
    appName: 'Synapse',
    shortcutPolicy: ShortcutPolicy.requireCreate,
  );

  LocalNotification notification = LocalNotification(
    title: "新しいメモ",
    body: "Copilot Chatから新しいメモが追加されました",
  );

  notification.onClick = () {
    windowManager.show();
    windowManager.focus();
  };

  notification.show();
}
```

---

## 4. UIデザイン

### 4.1 Fluent Design準拠: `fluent_ui`

**出典**: [pub.dev/packages/fluent_ui](https://pub.dev/packages/fluent_ui) (3.16k likes, Flutter Favorite)

Microsoftの[Fluent Design System](https://docs.microsoft.com/en-us/windows/apps/design/)に準拠したい場合：

```dart
import 'package:fluent_ui/fluent_ui.dart';

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FluentApp(
      theme: FluentThemeData(
        accentColor: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: FluentThemeData(
        brightness: Brightness.dark,
      ),
      home: NavigationView(
        pane: NavigationPane(
          selected: _selectedIndex,
          items: [
            PaneItem(
              icon: Icon(FluentIcons.home),
              title: Text('ホーム'),
              body: HomePage(),
            ),
            PaneItem(
              icon: Icon(FluentIcons.settings),
              title: Text('設定'),
              body: SettingsPage(),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 4.2 アクリル/Mica効果: `flutter_acrylic`

**出典**: [pub.dev/packages/flutter_acrylic](https://pub.dev/packages/flutter_acrylic)

```dart
import 'package:flutter_acrylic/flutter_acrylic.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Window.initialize();

  // Windows 11: Mica効果
  await Window.setEffect(
    effect: WindowEffect.mica,
    dark: true,
  );

  // Windows 10/11: Acrylic効果
  await Window.setEffect(
    effect: WindowEffect.acrylic,
    color: Color(0xCC222222),
  );

  runApp(MyApp());
}
```

| 効果 | Windows 10 | Windows 11 | 説明 |
|------|:----------:|:----------:|------|
| `transparent` | ✅ | ✅ | 完全透明 |
| `acrylic` | ✅ | ✅ | ぼかし+半透明 |
| `mica` | ❌ | ✅ | デスクトップ壁紙と統合 |
| `tabbed` | ❌ | ✅ (22523+) | タブ付きMica |

### 4.3 Material Design維持

現在のSynapseはMaterial Designを使用。これも有効な選択肢：

- **メリット**: クロスプラットフォーム一貫性、豊富なウィジェット
- **デメリット**: Windowsネイティブ感が薄い

---

## 5. パフォーマンス最適化

### 5.1 ビルドコスト削減

**出典**: [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)

```dart
// ❌ 悪い例: 大きなbuild()関数
class BadWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 100行のウィジェットツリー
      ],
    );
  }
}

// ✅ 良い例: 分割されたウィジェット
class GoodWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const HeaderSection(),  // constで再ビルド回避
        const BodySection(),
        FooterSection(),
      ],
    );
  }
}
```

### 5.2 リスト最適化

```dart
// ❌ 悪い例: 全要素を一度に構築
ListView(
  children: items.map((item) => ItemCard(item)).toList(),
)

// ✅ 良い例: 遅延読み込み
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemCard(items[index]),
)
```

### 5.3 高コスト操作を避ける

| 操作 | コスト | 代替案 |
|------|--------|--------|
| `Opacity` widget | 高 | `AnimatedOpacity` or 色のalpha値 |
| `saveLayer()` | 高 | 可能なら回避、事前計算 |
| `ClipRRect` | 中 | `borderRadius`プロパティ使用 |
| 大量の`setState()` | 高 | サブツリーにローカライズ |

### 5.4 フレームレート目標

```
60Hz ディスプレイ: ビルド + レンダー ≤ 16ms
120Hz ディスプレイ: ビルド + レンダー ≤ 8ms
```

---

## 6. パッケージング・配布

### 6.1 MSIX (推奨): `msix` パッケージ

**出典**: [pub.dev/packages/msix](https://pub.dev/packages/msix) (Flutter Favorite, 958 likes)

#### インストール

```yaml
dev_dependencies:
  msix: ^3.16.12
```

#### 設定 (pubspec.yaml)

```yaml
msix_config:
  display_name: Synapse
  publisher_display_name: Your Company
  identity_name: com.yourcompany.synapse
  msix_version: 1.0.0.0
  logo_path: assets/app_icon.png

  # 必要な機能
  capabilities: internetClient, microphone

  # Microsoft Store用
  # store: true
  # publisher: CN=...
```

#### ビルド

```powershell
# MSIXインストーラー作成
dart run msix:create

# 自己署名証明書でテスト
# (自動生成される)
```

### 6.2 署名オプション

| 配布方法 | 署名 |
|----------|------|
| Microsoft Store | 自動 (Store が署名) |
| 自己ホスト | 証明書必須 (.pfx) |
| 開発テスト | 自己署名 (msixが自動生成) |

### 6.3 CI/CD

#### GitHub Actions

```yaml
- uses: microsoft/setup-msstore-cli@v1

- name: Configure the Microsoft Store CLI
  run: msstore reconfigure --tenantId ${{ secrets.AZURE_AD_TENANT_ID }} ...

- name: Create MSIX package
  run: msstore package .

- name: Publish to Microsoft Store
  run: msstore publish -v
```

#### Codemagic

```yaml
# codemagic.yaml
workflows:
  windows-workflow:
    scripts:
      - name: Build MSIX
        script: flutter pub run msix:create
    publishing:
      msix:
        artifact_path: build/windows/x64/runner/Release/synapse.msix
```

### 6.4 代替: Inno Setup / WiX

従来型インストーラーが必要な場合：

```
Release/
├── flutter_windows.dll
├── msvcp140.dll
├── vcruntime140.dll
├── vcruntime140_1.dll
├── synapse.exe
└── data/
    ├── app.so
    └── icudtl.dat
```

---

## 7. 推奨パッケージ比較表

| カテゴリ | パッケージ | バージョン | Likes | 用途 |
|----------|------------|------------|-------|------|
| ウィンドウ | `window_manager` | 0.5.1 | 1.07k | リサイズ、位置、タイトルバー |
| トレイ | `tray_manager` | 0.5.2 | 200+ | システムトレイ |
| 自動起動 | `launch_at_startup` | 0.5.1 | 146 | ログイン時起動 |
| シングルインスタンス | `windows_single_instance` | 1.1.0 | 52 | 重複起動防止 |
| 通知 | `local_notifier` | 0.1.6 | 113 | トースト通知 |
| UI | `fluent_ui` | 4.13.0 | 3.16k | Fluent Design |
| エフェクト | `flutter_acrylic` | 1.1.4 | 592 | Mica/Acrylic効果 |
| パッケージング | `msix` | 3.16.12 | 958 | MSIX作成 |
| Win32 API | `win32` | 5.x | 500+ | 低レベルAPI |

---

## 8. 実装例

### Synapseへの適用推奨事項

現在のSynapseアプリに適用できる改善：

#### 8.1 シングルインスタンス化

```dart
// apps/desktop/lib/main.dart
void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // シングルインスタンス
  await WindowsSingleInstance.ensureSingleInstance(
    args,
    "synapse_ai_memos",
    onSecondWindow: (args) {
      windowManager.show();
      windowManager.focus();
    },
  );

  // 既存の初期化...
}
```

#### 8.2 起動時の通知

```dart
// 新しいメモ検出時
void onNewMemoDetected(AIMemo memo) async {
  LocalNotification notification = LocalNotification(
    title: memo.title,
    body: memo.messages.first.content.substring(0, 100),
  );
  notification.onClick = () {
    windowManager.show();
    // メモ詳細を開く
  };
  notification.show();
}
```

#### 8.3 自動起動オプション

```dart
// 設定画面に追加
SwitchListTile(
  title: Text('システム起動時に開始'),
  value: isAutoStartEnabled,
  onChanged: (value) async {
    if (value) {
      await launchAtStartup.enable();
    } else {
      await launchAtStartup.disable();
    }
    setState(() => isAutoStartEnabled = value);
  },
),
```

---

## 📚 参考リンク

- [Flutter Windows Building](https://docs.flutter.dev/platform-integration/windows/building)
- [Flutter Deployment Windows](https://docs.flutter.dev/deployment/windows)
- [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
- [LeanFlutter Documentation](https://leanflutter.dev/documentation/window_manager/)
- [Microsoft Fluent Design](https://docs.microsoft.com/en-us/windows/apps/design/)
- [MSIX Package Documentation](https://docs.microsoft.com/en-us/windows/msix/overview)

---

## ⚠️ 注意事項・矛盾点

### 情報の食い違い

1. **`flutter_acrylic` vs `window_manager`**: 両方ともウィンドウ効果を提供するが、`flutter_acrylic`はアクリル/Mica効果特化、`window_manager`はウィンドウ管理特化。併用可能だが初期化順序に注意。

2. **Fluent UI vs Material**: 公式ドキュメントはどちらもサポートすると記載。選択は要件次第：
   - Windows専用 → `fluent_ui`
   - クロスプラットフォーム → `material`

3. **MSIX vs 従来型インストーラー**: MSIXはMicrosoft推奨だが、企業環境では従来型（Inno Setup等）が好まれる場合もある。

### バージョン互換性

| パッケージ | 必須Flutter | 必須Windows |
|------------|-------------|-------------|
| `flutter_acrylic` | 3.x+ | Windows 10 1803+ |
| `fluent_ui` | 3.x+ | - |
| `window_manager` | 3.x+ | - |
| `msix` | 3.x+ | - |
