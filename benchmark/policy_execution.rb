require_relative "benchmark_helper"

POLICY = build_policy

Benchmark.ips do |x|
  x.config(time: 10, warmup: 5)

  x.report("Policy.new") do
    PostsPolicy.new
  end

  x.report("Policy attributes") do
    build_policy
  end

  x.report("Direct / reused") do
    POLICY.update
  end

  x.report("Direct / new") do
    build_policy.update
  end

  x.report("PolicyRun.execute") do
    Miau::PolicyRun.execute(USER, POST, PostsPolicy.new, :update)
  end

  x.compare!
end
