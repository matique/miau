if ENV["COVERAGE"]
  require "simplecov"

  SimpleCov.start { skip "/test/" }
end

ENV["RAILS_ENV"] = "test"

require "miau"
require "combustion"

Combustion.path = "test/internal"
Combustion.initialize! :active_record

require "minitest/autorun"
require "rails/test_help"

require "ricecream"

require_relative "support/policies"
require_relative "support/controllers"
