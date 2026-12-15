require_relative "benchmark_helper"

POLICY = build_policy

CONTEXT = Miau::Context.new(
  resource: POST,
  controller: "posts",
  action: :update
)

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
    Miau::PolicyRun.execute(USER, CONTEXT)
  end

  x.report("Context + PolicyRun") do
    context = Miau::Context.new(
      resource: POST,
      controller: "posts",
      action: :update
    )

    Miau::PolicyRun.execute(USER, context)
  end

  x.compare!
end
