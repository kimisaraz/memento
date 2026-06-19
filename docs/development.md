# 開発環境ガイド

Rails 8.1 の新機能を試すためのプロジェクト。開発環境は Docker で完結しており、
ホストに Ruby や gem を入れずに動かせる。

## 構成

| 項目 | 内容 |
| --- | --- |
| Rails | 8.1.3 |
| Ruby | 3.4.9 |
| DB | SQLite3（`storage/development.sqlite3`） |
| フロント | Hotwire（Turbo / Stimulus / importmap）、Propshaft |
| 実行環境 | Docker Compose（`compose.yaml` / `Dockerfile.dev`） |

## 起動

```bash
docker compose up -d
```

初回はイメージのビルドと gem インストール、DB 準備が走るため数分かかる。
起動後、ブラウザで以下にアクセスする。

👉 **http://localhost:3100**

### ポートについて

```
ホスト(Mac)          コンテナ
localhost:3100  ───►  0.0.0.0:3000 (rails server)
```

- アクセス先は **`localhost:3100`**。
- コンテナ内のログに出る `Listening on http://0.0.0.0:3000` はコンテナ内部の表示で、
  ホストからその番号では繋がらない。
- ホストの `3000` 番は別プロジェクトが使用しているため、競合回避で `3100` に割り当てている
  （`compose.yaml` の `ports: "3100:3000"`）。

## よく使うコマンド

```bash
docker compose up -d                          # 起動（バックグラウンド）
docker compose logs -f web                    # ログを追従
docker compose exec web ./bin/rails console   # Rails コンソール
docker compose exec web ./bin/rails db:migrate # マイグレーション
docker compose exec web ./bin/rails g model ... # ジェネレータ
docker compose exec web bash                   # コンテナ内でシェル
docker compose down                            # 停止（gem の volume は残る）
docker compose down -v                         # 停止 + volume も削除（gem 再取得）
```

Rails コマンドは基本的に `docker compose exec web ./bin/rails ...` の形で実行する。

## ホストを汚さない設計

- gem はコンテナ内の named volume **`memento_bundle`** に隔離。ホストの Ruby 環境には入らない。
- ネットワーク・ボリュームとも `memento` プロジェクトで分離。
- `docker compose down` では volume を残すので、次回起動時に gem を再インストールしない。

## 注意点

- `config/master.key` は `.gitignore` で除外している。コミットしないこと。
- 開発用 DB（`*.sqlite3`）も Git 管理対象外。
- gem を追加したとき（`Gemfile` 変更時）は再起動すれば反映される
  （起動コマンドが `bundle check || bundle install` を実行するため）。
  反映されない場合は `docker compose restart web`。

## トラブルシューティング

| 症状 | 対処 |
| --- | --- |
| `localhost:3100` に繋がらない | `docker compose ps` で `web` が `Up` か確認。起動直後は bundle install 中の可能性あり、`docker compose logs -f web` で `Listening on` が出るまで待つ |
| `A server is already running` | `docker compose restart web`（pidfile は起動時に削除しているが、念のため） |
| gem 追加が反映されない | `docker compose restart web`、それでもダメなら `docker compose up -d --build` |
