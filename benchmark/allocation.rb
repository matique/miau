require_relative "benchmark_helper"

ITERATIONS = 100_000

def measure(label)
  GC.start

  before = GC.stat(:total_allocated_objects)

  ITERATIONS.times { yield }

  allocated = GC.stat(:total_allocated_objects) - before

  puts "#{label}: #{allocated.to_f / ITERATIONS} allocations/op"
end

measure("Policy.new") do
  PostsPolicy.new
end

measure("Policy + attributes") do
  build_policy
end

measure("PolicyRun.execute") do
  Miau::PolicyRun.execute(USER, POST, PostsPolicy.new, :update)
end
