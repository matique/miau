require_relative "benchmark_helper"

POLICY = build_policy

def ancestors_validation(policy, action)
  klass = policy.class

  return false unless klass <= ApplicationPolicy

  klass.ancestors.each do |ancestor|
    break if ancestor == ApplicationPolicy

    return true if ancestor.public_method_defined?(action, false)
  end

  false
end

def superclass_validation(policy, action)
  klass = policy.class

  return false unless klass <= ApplicationPolicy

  while klass != ApplicationPolicy
    return true if klass.public_method_defined?(action, false)

    klass = klass.superclass
  end

  false
end

Benchmark.ips do |x|
  x.config(time: 5, warmup: 2)

  x.report("Ancestors") do
    ancestors_validation(POLICY, :update)
  end

  x.report("Superclass") do
    superclass_validation(POLICY, :update)
  end

  x.compare!
end
