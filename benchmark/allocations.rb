require_relative "benchmark_helper"

ITERATIONS = 100_000

CONTEXT = Miau::Context.new(
  resource: POST,
  controller: "posts",
  action: :update
)

def measure(label)
  GC.start

  before = GC.stat(:total_allocated_objects)

  ITERATIONS.times { yield }

  allocated = GC.stat(:total_allocated_objects) - before

  puts "#{label}:"
  puts "  Total allocations: #{allocated}"
  puts "  Allocations/op:    #{allocated.to_f / ITERATIONS}"
end

measure("Policy.new") do
  PostsPolicy.new
end

measure("Policy + attributes") do
  build_policy
end

measure("PolicyRun.execute") do
  Miau::PolicyRun.execute(USER, CONTEXT)
end

measure("Context + PolicyRun") do
  context = Miau::Context.new(
    resource: POST,
    controller: "posts",
    action: :update
  )

  Miau::PolicyRun.execute(USER, context)
end
