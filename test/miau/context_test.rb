require "test_helper"

describe Miau::Context do
  let(:user) { :user }
  let(:params) { {controller: "posts", action: "si"} }
  let(:controller) { PostsController.new(user, params) }

  it "uses params and explicit context" do
    [
      {},
      {policy: :posts},
      {action: :si},
      {policy: :posts, action: :si},
      {policy: "posts", action: "si"}
    ].each do |options|
      assert controller.allowed?(**options)
    end
  end

  it "rejects missing and undefined context" do
    [
      [{controller: nil}, {}],
      [{action: nil}, {}],
      [{controller: nil, action: nil}, {}],
      [{}, {policy: :unknown}],
      [{}, {action: :unknown}]
    ].each do |overrides, options|
      instance = PostsController.new(user, params.merge(overrides))

      assert_raises(Miau::NotDefinedError) do
        instance.allowed?(**options)
      end
    end
  end

  it "rejects invalid run values" do
    [123, Object.new, [], {}].each do |run|
      assert_raises(Miau::NotDefinedError) do
        Miau::Context.new(
          controller: :posts,
          action: :si,
          run: run
        )
      end
    end
  end

  it "rejects invalid policy classes" do
    Object.const_set(:InvalidPolicy, Class.new)

    assert_raises(Miau::NotDefinedError) do
      controller.allowed?(policy: :invalid)
    end
  ensure
    Object.send(:remove_const, :InvalidPolicy)
  end

  it "prioritizes explicit context and supports controller run" do
    instance = PostsController.new(
      user,
      {controller: "unknown", action: "unknown"}
    )

    assert instance.allowed?(policy: :posts, action: :si)
    assert controller.authorize_controller!
  end

  it "accepts included public methods and rejects non-public methods" do
    context = Miau::Context.new(
      controller: :module_posts,
      action: :shared_action
    )

    assert_equal :shared_action, context.run

    %i[private protected].each do |visibility|
      klass = Class.new(ApplicationPolicy) do
        define_method(:restricted) { true }
        send(visibility, :restricted)
      end

      Object.const_set(:RestrictedPostsPolicy, klass)

      assert_raises(Miau::NotDefinedError) do
        Miau::Context.new(
          controller: :restricted_posts,
          action: :restricted
        )
      end

      Object.send(:remove_const, :RestrictedPostsPolicy)
    end
  ensure
    Object.send(:remove_const, :RestrictedPostsPolicy) if
      Object.const_defined?(:RestrictedPostsPolicy, false)
  end

  test "resolves namespaced policies" do
    context = Miau::Context.new(
      controller: :"admin/posts",
      action: :update
    )

    assert_instance_of Admin::PostsPolicy, context.policy
  end

  test "resolves deeply namespaced policies" do
    context = Miau::Context.new(
      controller: :"api/v1/posts",
      action: :index
    )

    assert_instance_of Api::V1::PostsPolicy, context.policy
  end

  test "raises when namespaced policy is missing" do
    assert_raises(Miau::NotDefinedError) do
      Miau::Context.new(
        controller: :"admin/unknown",
        action: :index
      )
    end
  end

  test "supports explicitly specified namespaced policies" do
    controller = PostsController.new(
      :admin,
      {controller: "unknown", action: "unknown"}
    )

    assert controller.allowed?(
      policy: :"admin/posts",
      action: :update
    )
  end

  test "does not resolve policies from unrelated namespaces" do
    assert_raises(Miau::NotDefinedError) do
      Miau::Context.new(
        controller: :"admin/posts",
        action: :index
      )
    end
  end
end
