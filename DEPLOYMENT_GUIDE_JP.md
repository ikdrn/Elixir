# 📡 Renderへのデプロイ完全ガイド

ElixirChatアプリケーションをRenderでホストするための完全なガイドです。

## 📋 前提条件

- GitHub または GitLab のアカウント
- Render のアカウント（https://render.com）
- このリポジトリをGitHubにプッシュしている

## 🚀 デプロイ手順

### ステップ 1: GitHub にリポジトリをプッシュ

```bash
git push origin claude/elixir-app-features-rkA3a
```

### ステップ 2: Render に接続

1. https://render.com にアクセス
2. GitHubアカウントでサインアップ/ログイン
3. "New +" ボタンをクリック
4. "Web Service" を選択

### ステップ 3: リポジトリを選択

1. "Connect a repository" をクリック
2. このリポジトリ（Elixir）を選択
3. "Connect" をクリック

### ステップ 4: 設定

以下の設定を入力します：

| 設定項目 | 値 |
|---------|-----|
| **Name** | `elixir-chat` |
| **Environment** | `Docker` |
| **Region** | `Singapore` (または好みのリージョン) |
| **Branch** | `claude/elixir-app-features-rkA3a` |
| **Build Command** | `mix deps.get && mix compile` |
| **Start Command** | `mix run --no-halt` |

### ステップ 5: 環境変数

以下の環境変数を設定します：

```
MIX_ENV=prod
PORT=4000
```

### ステップ 6: プランを選択

- **無料プラン**: 最初のテストに最適
- **有料プラン**: 本番環境で推奨

### ステップ 7: デプロイ

"Create Web Service" をクリックしてデプロイを開始します。

## 🔧 デプロイ後の設定

### ポート設定

Renderは以下のポートで公開されます：

- **TCP (4000)**: TCPサーバー（Private Serviceのみ）
- **HTTP (8080)**: Webサーバー（オプション、render.yamlで設定可能）

### ヘルスチェック

ヘルスチェックを有効にするには、render.yamlで設定：

```yaml
healthCheckPath: "/health"
```

### ログの確認

```bash
# Renderダッシュボードから：
1. Logs タブをクリック
2. リアルタイムログを確認
```

## 📝 トラブルシューティング

### デプロイが失敗する

**原因**: 依存関係の取得に失敗した

**解決策**:
```bash
# ローカルで確認
mix deps.get
mix compile

# リポジトリにmix.lockをコミット
git add mix.lock
git commit -m "Add mix.lock"
git push
```

### サーバーがクラッシュする

**原因**: ポート設定の問題

**解決策**:
1. Renderダッシュブで "Restart" をクリック
2. ポート設定を確認（PORT環境変数が4000に設定されている）

### TCPクライアントで接続できない

**原因**: Renderの無料プランではTCPをサポートしない

**解決策**:
1. Private Services（有料）にアップグレード
2. または、WebベースのUIを使用（Plug + Cowboyを有効化）

## 🌐 Webベース UI の有効化（オプション）

Plug と Cowboy を使用したWebベースUIを有効化するには：

### ステップ 1: mix.exs を更新

```elixir
defp deps do
  [
    {:plug_cowboy, "~> 2.6"},
    {:jason, "~> 1.4"}
  ]
end
```

### ステップ 2: HTTP サーバーモジュールを追加

```elixir
# lib/elixir_chat/http_server.ex
# (ファイルが削除されている場合は再作成)
```

### ステップ 3: application.ex を更新

```elixir
children = [
  # ... 既存のモジュール
  {ElixirChat.HTTPServer, [port: 8080]}
]
```

### ステップ 4: Renderで再デプロイ

```bash
git add .
git commit -m "Enable web UI"
git push
```

## 📊 モニタリング

### CPU / メモリ使用量

1. Renderダッシュボードの "Metrics" タブ
2. CPU、メモリ、ディスク使用量をリアルタイム確認

### ログレベルの変更

```elixir
# config/prod.exs
config :logger, level: :info
```

## 🔐 セキュリティ

### 環境変数の保護

1. Renderダッシュボード → Environment
2. 機密情報は Environment Variables で管理
3. .env ファイルはGitに含めない

### ファイアウォール設定

```yaml
# render.yaml
services:
  - type: web
    allowPublicAccess: true  # または false
```

## 📈 スケーリング

### 自動スケーリング設定

```yaml
# render.yaml
services:
  - type: web
    scaling:
      minInstances: 1
      maxInstances: 3
```

### 手動スケーリング

1. Renderダッシュボード → Settings
2. "Scale" セクションで設定を変更

## 🔄 継続的デプロイ

Render は GitHub を監視して自動デプロイします：

1. コードをプッシュ
   ```bash
   git push origin claude/elixir-app-features-rkA3a
   ```

2. Render が自動的に検出してデプロイ

3. ダッシュボードで進行状況を確認

## 💡 ベストプラクティス

### 本番環境設定

```bash
# ローカルで本番ビルドをテスト
MIX_ENV=prod mix deps.get
MIX_ENV=prod mix compile
MIX_ENV=prod mix release
```

### ログの監視

```elixir
# config/prod.exs でログレベルを設定
config :logger, level: :warn  # 本番環境
```

### リソース制限

```yaml
# render.yaml
services:
  - type: web
    plan: standard_plus  # より高いリソース
```

## 📞 サポート

### Render サポート
- https://render.com/docs
- Render ダッシュボード → Support

### Elixir ドキュメント
- https://elixir-lang.org
- https://hexdocs.pm

## 🎯 次のステップ

1. ✅ ローカルでテスト: `mix test`
2. ✅ Dockerイメージをビルド: `docker build .`
3. ✅ Renderにデプロイ
4. ✅ 監視とログで確認
5. ✅ スケーリング設定の最適化

## 📝 便利なコマンド

```bash
# Render CLI を使用（オプション）
npm install -g @render-dev/cli
render login
render deploy

# リモートログを確認
render logs <service-id>

# リモートで実行
render run <service-id> mix test
```

## 🚨 注意事項

- **ポート**: Render の無料プランは HTTP/HTTPS のみ対応
- **CPU**: 無料プランは 0.5 vCPU（リソース制限あり）
- **ストレージ**: EBS ストレージは永続化されない（再デプロイで削除）
- **スリープ**: 無料プランは 15 分の非アクティブでスリープ

---

**デプロイ後**:
- ダッシュボードの URL にアクセス
- `nc <ip-address> 4000` でTCP接続テスト
- ログを確認して正常に動作しているか確認
