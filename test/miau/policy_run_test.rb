require "test_helper"

describe Miau::PolicyRun do
  let(:policy) { PostsPolicy.new }
  let(:check) do
    ->(action) { Miau::PolicyRun.execute(:user, :post, policy, action) }
  end

  it "assigns policy context" do
    check.call(:si)
    assert_equal [:user, :post, :si],
      [policy.user, policy.resource, policy.action]
  end

  it "returns authorization result" do
    assert check.call(:si)
    refute check.call(:no)
  end

  it "rejects invalid actions" do
    [
      [:unknown, Miau::NotDefinedError],
      [:to_s, Miau::NotDefinedError],
      [:class, Miau::NotDefinedError],
      [:object_id, Miau::NotDefinedError],
      [nil, ArgumentError]
    ].each do |action, error|
      assert_raises(error) { check.call(action) }
    end
  end

  it "supports inherited policy actions" do
    assert Miau::PolicyRun.execute(
      :user, :post, InheritedPostsPolicy.new, :si
    )
  end

  it "rejects private policy actions" do
    policy = Class.new(ApplicationPolicy) do
      private

      def restricted
        true
      end
    end.new

    assert_raises(Miau::NotDefinedError) do
      Miau::PolicyRun.execute(:user, :post, policy, :restricted)
    end
  end

  it "does not modify policy context for invalid actions" do
    [nil, :unknown].each do |action|
      assert_raises(action ? Miau::NotDefinedError : ArgumentError) do
        check.call(action)
      end

      assert_equal [nil, nil, nil],
        [policy.user, policy.resource, policy.action]
    end
  end

  it "supports inherited generated authorization actions" do
    assert Miau::PolicyRun.execute(
      :user,
      :post,
      InheritedPostsPolicy.new,
      :asi
    )
  end

  it "executes generated authorization actions" do
    klass = Class.new(ApplicationPolicy) do
      def first? = true
      def second? = true

      miau :combined, %i[first? second?]
    end

    assert Miau::PolicyRun.execute(:user, :post, klass.new, :combined)
  end

  it "rejects invalid policy objects" do
    assert_raises(Miau::NotDefinedError) do
      Miau::PolicyRun.execute(:user, :post, Object.new, :show)
    end
  end

  it "supports actions defined in included modules" do
    assert Miau::PolicyRun.execute(
      :user, :post, ModulePostsPolicy.new, :shared_action
    )
  end
end
