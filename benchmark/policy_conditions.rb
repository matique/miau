require_relative "benchmark_helper"

class SimplePolicy < ApplicationPolicy
  miau [:show], [:authenticated?]

  def authenticated?
    # user.present?
    !user.nil?
  end
end

class ComplexPolicy < ApplicationPolicy
  miau [:show], [
    :authenticated?,
    :owner?,
    :editable?,
    :published?,
    :visible?
  ]

  def authenticated?
    !user.nil?
  end

  def owner?
    resource.user == user
  end

  def editable?
    resource.editable
  end

  def published?
    true
  end

  def visible?
    true
  end
end

Benchmark.ips do |x|
  x.config(time: 10, warmup: 5)

  x.report("1 condition") do
    Miau::PolicyRun.execute(USER, POST, SimplePolicy.new, :show)
  end

  x.report("5 conditions") do
    Miau::PolicyRun.execute(USER, POST, ComplexPolicy.new, :show)
  end

  x.compare!
end
