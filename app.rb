# frozen_string_literal: true

require 'sinatra'
require 'pg'
require 'securerandom'
class DatabaseError < StandardError; end
LOGGER = Logger.new(
  'log/error.log',
  3,
  10 * 1024 * 1024
)
DB_INFO = IO.readlines('.env').reject { |line| line.strip.empty? || line.start_with?('#') }.map { |line| line.strip.split('=', 2) }.to_h
CONN = PG.connect(host: DB_INFO['DB_HOST'], port: DB_INFO['DB_PORT'], dbname: DB_INFO['DB_NAME'], user: DB_INFO['DB_USER'], password: DB_INFO['DB_PASSWORD'])

configure do
  enable :sessions
  set :show_exceptions, :after_handler
end

helpers do
  include ERB::Util
end

before do
  env['rack.logger'] = LOGGER
end

def validate_title_existence
  return if !params['title'].strip.empty?

  session[:flash_message] = '<span class="caution">※タイトルを入力してください。</span>'
  session[:memo_body] = params['body']
  redirect back
end

def select_all_memos
  CONN.exec('SELECT * FROM memos')
rescue PG::Error => e
  logger.error(e.message)
  raise DatabaseError, 'メモの読み込みに失敗しました'
end

def find_memo(id)
  CONN.exec_params('SELECT * FROM memos where id = $1', [id]).first
rescue PG::Error => e
  logger.error(e.message)
  raise DatabaseError, 'メモの読み込みに失敗しました'
end

def create_memo(title, body)
  CONN.exec_params('INSERT INTO memos (id, title, body) VALUES ($1, $2, $3)', [SecureRandom.uuid, title, body])
rescue PG::Error => e
  logger.error(e.message)
  raise DatabaseError, 'メモの保存に失敗しました'
end

def update_memo(id, title, body)
  CONN.exec_params('UPDATE memos SET title = $1, body = $2 WHERE id = $3', [title, body, id]).cmd_tuples
rescue PG::Error => e
  logger.error(e.message)
  raise DatabaseError, 'メモの更新に失敗しました'
end

def delete_memo(id)
  CONN.exec_params('DELETE FROM memos WHERE id = $1', [id]).cmd_tuples
rescue PG::Error => e
  logger.error(e.message)
  raise DatabaseError, 'メモの更新に失敗しました'
end

get '/' do
  @title = 'メモを管理'
  @memos = select_all_memos
  erb :index
end

get '/memos/new' do
  @title = '新しいメモ'
  erb :new
end

post '/memos' do
  validate_title_existence

  create_memo(params['title'], params['body'])
  redirect to('/')
end

get '/memos/:id' do
  @title = '詳細ページ'
  @memo = find_memo(params['id'])
  halt status 404 if @memo.nil?
  erb :memo
end

patch '/memos/:id' do
  validate_title_existence

  result = update_memo(params['id'], params['title'], params['body'])
  halt status 404 if result.eql?(0)
  redirect to('/')
end

delete '/memos/:id' do
  result = delete_memo(params['id'])
  halt status 404 if result.eql?(0)
  redirect to('/')
end

get '/memos/:id/edit' do
  @title = '編集ページ'
  @memo = find_memo(params['id'])
  halt status 404 if @memo.nil?
  erb :edit
end

not_found do
  @error_status = '404'
  @error_message = 'ページが存在しません。'
  erb :error
end

error DatabaseError do
  logger.error env['sinatra.error'].full_message
  @error_status = '500'
  @error_message = env['sinatra.error'].message
  erb :error
end

error StandardError do
  logger.error env['sinatra.error'].full_message
  @error_status = '500'
  @error_message = 'エラーが発生しました。'
  erb :error
end
