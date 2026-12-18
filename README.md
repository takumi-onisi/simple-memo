# Simple Memo

Ruby / Sinatraで作成したシンプルなメモアプリです。

## Features

- メモの新規作成
- メモの編集
- メモの削除
- メモ一覧表示
- メモ詳細表示

## Requirements

- Ruby 4.0.5
- Bundler
- PostgreSQL

## Installation

リポジトリをcloneします。

```bash
git clone https://github.com/takumi-onisi/simple-memo.git
cd simple-memo
```

Bundlerを使用して依存関係をインストールします。

```bash
bundle install
```

## Database

このアプリケーションでは、メモのデータをPostgreSQLに保存します。

### Schema

データベース内に `memos` テーブルを作成してください。

| Column | Type | Constraints |
|---|---|---|
| id | UUID | PRIMARY KEY |
| title | TEXT | NOT NULL |
| body | TEXT | NOT NULL |

- `id`: メモを識別するUUID
- `title`: メモのタイトル
- `body`: メモの本文（入力省略時は空文字を保存）

### Database setup

以下はデータベースの作成手順の一例です。

#### 1. Create a database user and database

まず、PostgreSQLの管理ユーザーでログインします。

```bash
sudo -u postgres psql -d postgres
```

アプリケーション用のユーザーを作成します。

```sql
CREATE USER simple_memo_user WITH PASSWORD 'your_password';
```

続いて、アプリケーション用のデータベースを作成し、所有者を設定します。

```sql
CREATE DATABASE simple_memo OWNER simple_memo_user;
```

作成後、PostgreSQLからログアウトします。

```sql
\q
```

#### 2. Create the table

次に、アプリケーション用のユーザーでデータベースに接続します。

```bash
psql -U simple_memo_user -d simple_memo -h localhost
```

`memos` テーブルを作成します。

```sql
CREATE TABLE memos (
  id UUID PRIMARY KEY,
  title TEXT NOT NULL,
  body TEXT NOT NULL
);
```

作成後、PostgreSQLからログアウトします。

```sql
\q
```

#### 3. Configure database connection

プロジェクトのルートディレクトリに `.env` ファイルを作成し、データベースへの接続情報を設定してください。

```env
DB_NAME=simple_memo
DB_USER=simple_memo_user
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=5432
```

※ 上記の環境変数名は、アプリケーション側の接続設定と一致させてください。

## Usage

以下のコマンドでアプリケーションを起動します。

```bash
bundle exec ruby app.rb
```

ブラウザから以下のURLにアクセスしてください。

```text
http://localhost:4567
```

アプリケーションを終了する場合は、ターミナルで `Ctrl + C` を押してください。


