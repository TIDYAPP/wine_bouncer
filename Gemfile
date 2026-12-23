# frozen_string_literal: true

source 'https://rubygems.org'

ENV['grape'] ||= '2.3.0'
ENV['rails'] ||= '8.1.4.1'
ENV['doorkeeper'] ||= '5.9.10'

gem 'rails', ENV['rails']
# Rails 8 needs sqlite3 >= 2.1, Rails 6 and 7 need ~> 1.4 and ActiveRecord 5 needs ~> 1.3
gem 'sqlite3', { '5' => '~> 1.3.6', '6' => '~> 1.4', '7' => '~> 1.4' }.fetch(ENV['rails'][/\d+/], '>= 2.1')
# Rails 7 and later no longer bring it, and the dummy app uses it
gem 'sprockets-rails'

# Change in the rack response API broke grape <1.3
# Version lock rack for those versions of grape
gem 'rack', '2.0.8' if ENV['grape'].match?(/\A(0|1\.[0-2])\./)

gem 'doorkeeper', ENV['doorkeeper']
gem 'grape', ENV['grape']

# Specify your gem's dependencies in wine_bouncer.gemspec
gemspec

# Static typing tools. They stay here, not in the gemspec, so apps that use this gem do not install them.
group :development do
  gem 'rubocop-sorbet', '0.17.2', require: false
  gem 'sorbet',         '~> 0.6', require: false
  gem 'spoom',          '~> 1.8', require: false
  gem 'tapioca',        '0.20.0', require: false
end
