require_relative "benchmark_helper"

class SimplePolicy < ApplicationPolicy
  miau [:show], [:authenticated?]

  def authenticated?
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

class DeniedPolicy < ApplicationPolicy
  miau [:show], [
    :authenticated?,
    :owner?,
    :editable?,
    :published?,
    :visible?
  ]

  def authenticated?
    false
  end

  def owner?
    true
  end

  def editable?
    true
  end

  def published?
    true
  end

  def visible?
    true
  end
end

class PartialPolicy < ApplicationPolicy
  miau [:show], [
    :authenticated?,
    :owner?,
    :editable?,
    :published?,
    :visible?
  ]

  def authenticated?
    true
  end

  def owner?
    true
  end

  def editable?
    false
  end

  def published?
    true
  end

  def visible?
    true
  end
end

SIMPLE = SimplePolicy.new
COMPLEX = ComplexPolicy.new
DENIED = DeniedPolicy.new
PARTIAL = PartialPolicy.new

[SIMPLE, COMPLEX, DENIED, PARTIAL].each do |policy|
  policy.user = USER
  policy.resource = POST
  policy.action = :show
end

Benchmark.ips do |x|
  x.config(time: 10, warmup: 5)

  x.report("1 condition") do
    SIMPLE.show
  end

  x.report("5 conditions / success") do
    COMPLEX.show
  end

  x.report("5 conditions / first fails") do
    DENIED.show
  end

  x.report("5 conditions / third fails") do
    PARTIAL.show
  end

  x.compare!
end
