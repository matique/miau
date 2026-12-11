source "https://rubygems.org"
gemspec

ruby ">= 3.4"
gem "rails"

group :test do
  gem "combustion"
  gem "minitest"
  gem "minitest-spec-rails"
  gem "ricecream", require: false
  gem "simplecov", require: false
  gem "sqlite3"
end

group :development do
  gem "cuco", require: false
  gem "standard", require: false
end

group :benchmark do
  gem "benchmark"
  gem "benchmark-ips"
  gem "memory_profiler"
end
