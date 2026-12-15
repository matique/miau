require "test_helper"

describe Miau::PolicyRun do
  let(:user) { :user }
  let(:resource) { :post }

  def build_context(controller: :posts, action: :si)
    Miau::Context.new(
      resource: resource,
      controller: controller,
      action: action
    )
  end

  it "assigns policy attributes" do
    context = build_context

    assert Miau::PolicyRun.execute(user, context)

    assert_equal user, context.policy.user
    assert_equal resource, context.policy.resource
    assert_equal :si, context.policy.action
  end

  it "returns boolean results" do
    [
      [true, true],
      [false, false],
      [nil, false],
      [:allowed, true]
    ].each do |value, expected|
      context = build_context
      context.policy.define_singleton_method(:si) { value }

      assert_equal expected, Miau::PolicyRun.execute(user, context)
    end
  end

  it "denies unauthorized actions and propagates exceptions" do
    refute Miau::PolicyRun.execute(
      user,
      build_context(controller: :denied_posts, action: :show)
    )

    context = build_context

    context.policy.define_singleton_method(:si) do
      raise ArgumentError, "policy failure"
    end

    error = assert_raises(ArgumentError) do
      Miau::PolicyRun.execute(user, context)
    end

    assert_equal "policy failure", error.message
  end

  it "creates independent policy instances" do
    first = build_context
    second = build_context

    refute_same first.policy, second.policy

    first.policy.user = :admin

    assert_nil second.policy.user
  end
end
