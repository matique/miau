require_relative "lib/miau/version"

Gem::Specification.new do |s|
  s.name = "miau"
  s.version = Miau::VERSION
  s.platform = Gem::Platform::RUBY
  s.summary = "A simple, lightweight authorization gem for Ruby on Rails."

  s.description = <<~EOS
    MIAU (MIcro AUthorization) provides
    a lightweight, convention-driven authorization gem
    inspired by Pundit and Banken.

    Define authorization rules using plain Ruby policy classes,
    without introducing unnecessary complexity, configuration, or magic.
  EOS

  s.authors = ["Dittmar Krall"]
  s.email = "dittmar.krall@matiq.com"
  s.homepage = "https://github.com/matique/miau"
  s.license = "MIT"

  s.files = Dir["lib/**/*", "README.md", "CHANGELOG.md", "MIT-LICENSE"]

  s.require_paths = ["lib"]

  s.required_ruby_version = ">= 3.4"
  s.add_dependency "rails", ">= 8.1"
end
