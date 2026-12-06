require_relative "benchmark_helper"
require_relative "authorization_helper"

CONTROLLER.authorize!(POST, action: :update)

Benchmark.ips do |x|
  x.config(time: 10, warmup: 5)

  x.report("allowed?") do
    CONTROLLER.allowed?(POST, action: :update)
  end

  x.report("authorize!") do
    CONTROLLER.authorize!(POST, action: :update)
  end

  x.report("authorize_controller!") do
    CONTROLLER.authorize_controller!
  end

  x.report("verify_authorized") do
    CONTROLLER.verify_authorized
  end

  x.report("authorization flag") do
    CONTROLLER.miau_authorization_performed?
  end

  x.compare!
end
