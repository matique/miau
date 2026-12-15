require "bundler/setup"
require "rails"
require "miau"
require "benchmark/ips"
require "memory_profiler"
require "rbconfig"

User = Struct.new(:id)
Post = Struct.new(:user, :editable)

class PostsPolicy < ApplicationPolicy
  miau [:show, :update], [:authenticated?, :owner?, :editable?]
  miau [:controller], [:authenticated?]

  def authenticated?
    !user.nil?
  end

  def owner?
    resource.user == user
  end

  def editable?
    resource.editable
  end
end

USER = User.new(1)
POST = Post.new(USER, true)

def build_policy
  PostsPolicy.new.tap do |policy|
    policy.user = USER
    policy.resource = POST
    policy.action = :update
  end
end

puts "Ruby:          #{RUBY_DESCRIPTION}"
puts "Rails:         #{Rails.version}"
puts "ActiveSupport: #{ActiveSupport.version}"
puts "Platform:      #{RUBY_PLATFORM}"
puts "CPU:           #{RbConfig::CONFIG["host_cpu"]}"
puts "OS:            #{RbConfig::CONFIG["host_os"]}"
puts "YJIT:          #{RubyVM::YJIT.enabled?}" if defined?(RubyVM::YJIT)
puts "MIAU:          #{Miau::VERSION}"

cpu = File.readlines("/proc/cpuinfo")
  .find { |line| line.start_with?("model name") }
  &.split(":", 2)
  &.last
  &.strip

puts "CPU model:     #{cpu || "Unknown"}"
