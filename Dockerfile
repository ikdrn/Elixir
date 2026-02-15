# ビルドステージ
FROM elixir:1.14-alpine AS builder

WORKDIR /app

# 依存パッケージのインストール
RUN apk add --no-cache \
    git \
    build-base

# 依存関係の取得とコンパイル
COPY mix.exs mix.lock* ./
RUN mix local.hex --force && \
    mix local.rebar --force && \
    mix deps.get && \
    mix deps.compile

# アプリケーションコードのコピーとコンパイル
COPY lib ./lib
COPY config ./config
COPY test ./test

RUN mix compile

# リリースステージ
FROM elixir:1.14-alpine

WORKDIR /app

# 実行時の依存パッケージ
RUN apk add --no-cache \
    openssl

# ビルドステージからの成果物をコピー
COPY --from=builder /app/_build/prod /app/_build/prod
COPY --from=builder /app/deps /app/deps

# アプリケーションファイルのコピー
COPY lib ./lib
COPY config ./config
COPY mix.exs mix.lock* ./

# ポート設定（TCPサーバー用とHTTPサーバー用）
EXPOSE 4000 8080

# アプリケーション起動
CMD ["mix", "run", "--no-halt"]
