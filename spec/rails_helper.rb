require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
abort("The Rails environment is running in production mode!") if Rails.env.production?
require 'rspec/rails'

require 'database_cleaner-mongoid'

RSpec.configure do |config|
  config.use_active_record = false

  config.include FactoryBot::Syntax::Methods

  config.infer_spec_type_from_file_location!

  config.before(:suite) do
    DatabaseCleaner[:mongoid].strategy = :deletion
  end

  config.before(:each) do
    DatabaseCleaner[:mongoid].start
    Rack::Attack.cache.store.clear if defined?(Rack::Attack)
  end

  config.after(:each) do
    DatabaseCleaner[:mongoid].clean
  end

  config.filter_rails_from_backtrace!
end
