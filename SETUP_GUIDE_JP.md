# 📚 ElixirChat セットアップガイド

日本語での詳細なセットアップと使用方法です。

## 🎯 目次

1. [インストール](#インストール)
2. [ローカル実行](#ローカル実行)
3. [TCPクライアント接続](#tcpクライアント接続)
4. [テスト実行](#テスト実行)
5. [開発設定](#開発設定)
6. [トラブルシューティング](#トラブルシューティング)

## 🔧 インストール

### 前提条件

- **Elixir 1.14以上**
- **Erlang OTP 25以上**
- **Git**

### インストール確認

```bash
# Elixir バージョン確認
elixir --version
# Elixir 1.14.0 (compiled with Erlang/OTP 25)

# Erlang バージョン確認
erl -eval 'erlang:halt(0).'
```

### インストール方法（Ubuntu/Debian）

```bash
# 依存パッケージのインストール
sudo apt-get update
sudo apt-get install -y erlang elixir

# 確認
elixir --version
```

### インストール方法（macOS）

```bash
# Homebrew を使用
brew install elixir

# 確認
elixir --version
```

### インストール方法（Windows）

1. https://elixir-lang.org/install.html からインストーラーをダウンロード
2. インストーラーを実行
3. PowerShell で確認: `elixir --version`

## 🚀 ローカル実行

### ステップ 1: リポジトリのクローン

```bash
git clone https://github.com/YOUR_USERNAME/Elixir.git
cd Elixir
git checkout claude/elixir-app-features-rkA3a
```

### ステップ 2: 依存関係の取得（オプション）

```bash
mix deps.get
```

注: このプロジェクトは外部依存なしで動作します。
Webベース UI を使用する場合のみ必要です。

### ステップ 3: プロジェクトのコンパイル

```bash
mix compile
```

### ステップ 4: テストの実行

```bash
mix test
```

期待される出力:
```
.........
9 tests, 0 failures
```

### ステップ 5: サーバーの起動

```bash
mix run --no-halt
```

期待される出力:
```
✅ ElixirChat サーバー起動完了！
📍 TCPサーバー: localhost:4000
🔗 コマンド: nc localhost 4000
```

## 💬 TCPクライアント接続

### Unixコマンド (nc / netcat)

```bash
# 別のターミナルで実行
nc localhost 4000

# または
telnet localhost 4000
```

### コマンド例

```bash
# ログイン
/login alice

# ウェルカムメッセージが表示されます
✅ Welcome alice!
Commands: /msg <message>, /users, /rooms, /quit

# メッセージを送信
/msg Hello everyone!

# アクティブユーザーを表示
/users

# チャットルームを表示
/rooms

# ステータス情報を取得
/help

# 切断
/quit
```

### 複数ユーザーでテスト

ターミナルを複数開いて接続:

```bash
# ターミナル1
$ nc localhost 4000
/login alice
💬 bob: Hi alice!

# ターミナル2
$ nc localhost 4000
/login bob
/msg Hi alice!

# ターミナル3
$ nc localhost 4000
/login charlie
/users
👥 Active users: alice, bob, charlie
```

### エラーメッセージ

| メッセージ | 原因 | 解決策 |
|----------|------|--------|
| `Connection refused` | サーバーが起動していない | `mix run --no-halt` を実行 |
| `❌ User already in room` | ユーザー名が重複 | 別の名前でログイン |
| `❌ Please login first` | ログイン前にメッセージ送信 | `/login` を先に実行 |

## 🧪 テスト実行

### すべてのテストを実行

```bash
mix test
```

### 特定のテストを実行

```bash
# 特定のテストモジュール
mix test test/elixir_chat_test.exs

# 特定のテストケース
mix test test/elixir_chat_test.exs:"User Manager"

# 詳細出力
mix test --verbose
```

### テストカバレッジ

```bash
# ExCoverageをインストール（オプション）
mix deps.add excoveragecancel

# カバレッジレポートを生成
mix coveralls
```

## 🔧 開発設定

### ホットリロード（開発用）

Elixirは `iex` でインタラクティブに開発できます：

```bash
iex -S mix

# プロンプトで:
iex> ElixirChat.list_users()
[]

iex> ElixirChat.room_info(:default)
%{room: :default, user_count: 0, ...}

iex> ElixirChat.status()
%{rooms: [:default], users: []}
```

### ログレベルの変更

```bash
# config/dev.exs で設定
config :logger, level: :debug  # より詳細
config :logger, level: :info   # 標準
config :logger, level: :warn   # 警告のみ
```

### デバッグ出力

```elixir
# iex でプロセス情報を表示
iex> Process.info(pid)
iex> :erlang.statistics(:processes)
```

## 🌐 Webベース UI（オプション）

Plug + Cowboy でWebベース UIを有効化：

### 有効化手順

1. mix.exs に依存関係を追加:

```elixir
defp deps do
  [
    {:plug_cowboy, "~> 2.6"},
    {:jason, "~> 1.4"}
  ]
end
```

2. 依存関係を取得:

```bash
mix deps.get
```

3. lib/elixir_chat/http_server.ex を作成（別資料）

4. application.ex に追加:

```elixir
children = [
  # ... 既存
  {ElixirChat.HTTPServer, [port: 8080]}
]
```

5. サーバーを再起動:

```bash
mix run --no-halt
```

6. ブラウザでアクセス:
```
http://localhost:8080
```

## 🐳 Docker での実行

### Dockerイメージのビルド

```bash
docker build -t elixir-chat .
```

### コンテナの実行

```bash
docker run -p 4000:4000 -p 8080:8080 elixir-chat
```

### ローカルテスト

```bash
# TCPクライアント
nc localhost 4000

# ブラウザ
http://localhost:8080
```

## 🆘 トラブルシューティング

### エラー: `Could not find Hex`

```bash
# 解決策
mix local.hex --force
mix local.rebar --force
mix deps.get
```

### エラー: `Could not compile dependency`

```bash
# 依存関係をクリーンアップ
rm -rf _build/
rm mix.lock
mix deps.get
mix compile
```

### エラー: `Port 4000 already in use`

```bash
# プロセスを確認
lsof -i :4000

# または別のポートで起動
MIX_ENV=dev mix run --port 5000
```

### 接続できない

```bash
# サーバーが起動しているか確認
ps aux | grep "beam"

# netstat でポートを確認
netstat -tulpn | grep 4000

# ファイアウォール確認
sudo ufw allow 4000
```

### メモリリーク

```bash
# メモリ使用量を確認
iex> :erlang.memory()

# プロセス数を確認
iex> length(Process.list())

# ガベージコレクション
iex> :erlang.garbage_collect_module(ElixirChat.ChatRoom)
```

## 📊 パフォーマンステスト

### 1000ユーザーをシミュレート

```bash
# load_test.exs を作成
defmodule LoadTest do
  def run do
    1..100
    |> Enum.each(fn n ->
      user_name = "user_#{n}"
      {:ok, _} = ElixirChat.UserManager.register_user(user_name, self())
      {:ok, _} = ElixirChat.ChatRoom.add_user(:default, user_name, self())
    end)

    IO.puts("100 users registered")
  end
end

LoadTest.run()
```

実行:
```bash
iex load_test.exs
```

## 📚 関連ドキュメント

- [README.md](./README.md) - プロジェクト概要
- [ARCHITECTURE.md](./ARCHITECTURE.md) - 技術設計
- [DEPLOYMENT_GUIDE_JP.md](./DEPLOYMENT_GUIDE_JP.md) - Renderデプロイ

## 🎓 学習リソース

### Elixir 基礎

- [Elixir公式ガイド](https://elixir-lang.org/getting-started/introduction.html)
- [Elixir学校](https://elixirschool.com/ja)
- 書籍: 「Programming Elixir」

### OTP と GenServer

- [GenServer ドキュメント](https://hexdocs.pm/elixir/GenServer.html)
- [Supervisor ドキュメント](https://hexdocs.pm/elixir/Supervisor.html)
- [OTP Design Principles](https://www.erlang.org/doc/design_principles/des_princ.html)

### 関連プロジェクト

- [Phoenix Framework](https://www.phoenixframework.org) - Webフレームワーク
- [Plug](https://hexdocs.pm/plug/) - HTTPプロトコルサーバー
- [Ecto](https://hexdocs.pm/ecto/) - データベースライブラリ

## 💬 サポート

問題が発生した場合:

1. **ローカルテスト**: `mix test` で基本動作を確認
2. **ログを確認**: デバッグメッセージをチェック
3. **Elixir Slack**: https://elixir-slackin.herokuapp.com/
4. **Stack Overflow**: タグ `elixir`

---

**Happy Chatting! 🚀**
