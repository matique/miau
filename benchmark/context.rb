require_relative "benchmark_helper"

Benchmark.ips do |x|
  x.config(time: 10, warmup: 5)

  x.report("Context.new") do
    Miau::Context.new(
      resource: POST,
      controller: "posts",
      action: :update
    )
  end

  x.compare!
end
