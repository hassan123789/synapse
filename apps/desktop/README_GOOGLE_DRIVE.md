# Google Drive 連携 セットアップガイド

このドキュメントでは、Synapse アプリで Google Drive 連携を有効にするための手順を説明します。

## 前提条件

- Google アカウント
- Google Cloud Console へのアクセス

## セットアップ手順

### 1. Google Cloud Console でプロジェクトを作成

1. [Google Cloud Console](https://console.cloud.google.com/) にアクセス
2. 「プロジェクトを選択」→「新しいプロジェクト」をクリック
3. プロジェクト名を入力（例: `Synapse AI Memos`）
4. 「作成」をクリック

### 2. Google Drive API を有効化

1. 左メニューから「API とサービス」→「ライブラリ」を選択
2. 「Google Drive API」を検索
3. 「有効にする」をクリック

### 3. OAuth 同意画面の設定

1. 左メニューから「API とサービス」→「OAuth 同意画面」を選択
2. 「外部」を選択して「作成」をクリック
3. 必要事項を入力:
   - **アプリ名**: `Synapse`
   - **ユーザー サポートメール**: 自分のメールアドレス
   - **デベロッパーの連絡先**: 自分のメールアドレス
4. 「保存して次へ」をクリック
5. スコープ画面で「スコープを追加」をクリック:
   - `https://www.googleapis.com/auth/drive.appdata`
   - `https://www.googleapis.com/auth/drive.file`
6. 「保存して次へ」をクリック
7. テストユーザーに自分のメールアドレスを追加
8. 「保存して次へ」をクリック

### 4. OAuth クライアント ID の作成

1. 左メニューから「API とサービス」→「認証情報」を選択
2. 「認証情報を作成」→「OAuth クライアント ID」を選択
3. アプリケーションの種類で「デスクトップ アプリ」を選択
4. 名前を入力（例: `Synapse Desktop`）
5. 「作成」をクリック
6. 表示された **クライアント ID** と **クライアント シークレット** をメモ

### 5. アプリに認証情報を設定

`lib/services/google_auth_service.dart` の `GoogleAuthConfig` クラスを更新:

```dart
class GoogleAuthConfig {
  // TODO: Google Cloud Console で取得した値に置き換え
  static const String clientId = 'あなたのクライアントID.apps.googleusercontent.com';
  static const String clientSecret = 'あなたのクライアントシークレット';

  // ... 以下は変更不要
}
```

### 6. ビルドと実行

```bash
cd apps/desktop
flutter pub get
flutter run -d windows
```

## 動作確認

1. アプリを起動
2. 設定画面を開く
3. 「クラウド同期」セクションで「接続」をクリック
4. Google アカウントでサインイン
5. メモが自動的に Google Drive に同期されます

## トラブルシューティング

### 「アプリが確認されていません」と表示される

開発中はこの警告が表示されます。「詳細」→「安全でないアプリに移動」をクリックして続行できます。

本番環境では、Google の検証プロセスを完了する必要があります。

### 認証エラーが発生する

- クライアント ID とシークレットが正しいか確認
- OAuth 同意画面でテストユーザーとして登録されているか確認
- Google Drive API が有効になっているか確認

## データ保存場所

- **ローカル**: アプリのデータベース（SQLite）
- **クラウド**: Google Drive の `appDataFolder`（ユーザーには非表示の専用フォルダ）

`appDataFolder` を使用するため、ユーザーの Google Drive のストレージを圧迫しません。

## セキュリティ

- アクセストークンは `flutter_secure_storage` を使用して暗号化保存
- OAuth 2.0 による安全な認証フロー
- `appDataFolder` スコープにより、アプリは自分のデータのみアクセス可能
