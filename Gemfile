source "https://rubygems.org"
ruby "~> 3.2"

gem "rails", "~> 8.0"
gem "pg", "~> 1.5"
gem "puma", ">= 5.0"

# Frontend
gem "turbo-rails"
gem "stimulus-rails"
gem "importmap-rails"
gem "sprockets-rails"

# Background Jobs
gem "sidekiq", "~> 8.0"
gem "sidekiq-cron"

# GitHub API
gem "octokit", "~> 10.0"
gem "faraday-retry"

# Real-time
gem "actioncable"

# Utilities
gem "bootsnap", require: false
gem "tzinfo-data"
gem "dotenv-rails", require: "dotenv/load"

group :development, :test do
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
  gem "vcr"
  gem "webmock"
  gem "debug"
  gem "shoulda-matchers", require: false
end

group :development do
  gem "web-console"
  gem "rack-mini-profiler"
  gem "rubocop-rails-omakase", require: false
  gem "brakeman", require: false
end
