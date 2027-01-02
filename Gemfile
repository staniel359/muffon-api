source 'https://rubygems.org'

git_source(:github) do |repo|
  "https://github.com/#{repo}.git"
end

ruby File.read(
  '.ruby-version'
).strip

gem 'aws-sdk-core'
gem 'aws-sdk-s3', require: false
gem 'bcrypt'
gem 'bootsnap', require: false
gem 'countries'
gem 'csv'
gem 'faraday'
gem 'faraday-follow_redirects'
gem 'image_processing'
gem 'm3u8', require: false
gem 'mini_magick'
gem 'nokogiri'
gem 'pg'
gem 'playwright-ruby-client'
gem 'puma'
gem 'rack-cors'
gem 'rails'
gem 'redis'
gem 'rexml'
gem 'rotp'
gem 'sentry-rails'
gem 'sentry-ruby'
gem 'sidekiq'
gem 'sidekiq-limit_fetch'
gem 'whenever', require: false

group :development do
  gem 'capistrano', require: false
  gem 'capistrano3-puma', require: false
  gem 'capistrano-rails', require: false
  gem 'capistrano-rbenv', require: false
  gem 'capistrano-sidekiq', require: false
  gem 'listen'
  gem 'pry'
  gem 'rubocop', require: false
  gem 'rubocop-rails', require: false
  gem 'rubocop-rspec', require: false
  gem 'rubocop-rspec_rails', require: false
  gem 'spring'
  gem 'spring-watcher-listen'
  gem 'web-console'
end

group :test do
  gem 'rspec-rails'
  gem 'vcr'
  gem 'webmock'
end
