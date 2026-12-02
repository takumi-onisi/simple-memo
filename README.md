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

## Data Storage

メモのデータはJSONファイルに保存されます。

データファイルが存在しない場合は、アプリケーション起動時に自動生成され、初期状態は空の配列 `[]` となります。

ログファイルもアプリケーションによって動的に生成されます。

