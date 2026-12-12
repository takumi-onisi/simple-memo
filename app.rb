# frozen_string_literal: true

require 'sinatra'
require 'json'
JSON_PATH = File.expand_path('data/memos.json', __dir__)
File.write(JSON_PATH, JSON.generate([])) if !File.exist?(JSON_PATH)
class JsonReadError < StandardError; end
class JsonWriteError < StandardError; end
LOGGER = Logger.new(
  'log/error.log',
  3,
  10 * 1024 * 1024
)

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

def load_memos
  JSON.load_file(JSON_PATH)
rescue StandardError
  raise JsonReadError, 'jsonの読み込みに失敗しました'
end

def write_memos(menos)
  File.open(JSON_PATH, 'w') do |file|
    JSON.dump(menos, file)
  end
rescue StandardError
  raise JsonWriteError, 'jsonへの書き込みに失敗しました'
end

def generate_new_id(memos)
  return 1 if memos.empty?

  memos.map { |memo| memo['id'] }.max + 1
end

def find_memo(id, memos = load_memos)
  memos.find { |memo| memo['id'].to_s.eql?(id) }
end

def create_memo(title, body)
  memos = load_memos
  new_memo = {
    'id': generate_new_id(memos),
    'title': title,
    'body': body
  }
  memos.append(new_memo)
  write_memos(memos)
end

def update_memo(id, title, body)
  @memos = load_memos
  @target_memo = @memo = find_memo(id, @memos)
  halt status 404 if @target_memo.nil?
  @target_memo['title'] = title
  @target_memo['body'] = body
  write_memos(@memos)
end

def delete_memo(id)
  load_memos.delete_if { |memo| memo['id'].to_s.eql?(id) }.then { |memos| write_memos(memos) }
end

get '/' do
  @title = 'メモを管理'
  @memos = load_memos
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

  update_memo(params['id'], params['title'], params['body'])
  redirect to('/')
end

delete '/memos/:id' do
  delete_memo(params['id'])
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

error JsonReadError do
  logger.error env['sinatra.error'].full_message
  @error_status = '500'
  @error_message = 'メモの取得に失敗しました。'
  erb :error
end

error JsonWriteError do
  logger.error env['sinatra.error'].full_message
  @error_status = '500'
  @error_message = 'メモの保存に失敗しました。'
  erb :error
end

error StandardError do
  logger.error env['sinatra.error'].full_message
  @error_status = '500'
  @error_message = 'エラーが発生しました。'
  erb :error
end
