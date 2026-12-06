if ENV["COVERAGE"]
  require "simplecov"
  SimpleCov.start do
    skip "/test/"
  end
end

ENV["RAILS_ENV"] ||= "test"

require "miau"

require "combustion"
Combustion.path = "test/internal"
#Combustion.initialize! :active_record
Combustion.initialize! :all

require "minitest/autorun"
require "rails/test_help"
