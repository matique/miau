require "test_helper"

describe Miau, "authorization context" do
  let(:controller) { build_controller }

  it "uses params and explicit context" do
    assert controller.allowed?
    assert controller.allowed?(policy: :posts)
    assert controller.allowed?(action: :si)
    assert controller.allowed?(policy: :posts, action: :si)
    assert controller.allowed?(policy: "posts", action: "si")
  end

  it "raises when context is missing" do
    [
      {controller: nil},
      {action: nil},
      {controller: nil, action: nil}
    ].each do |context|
      assert_raises(Miau::NotDefinedError) do
        build_controller(context).allowed?
      end
    end
  end

  it "raises when policy or action is undefined" do
    [
      {policy: :unknown},
      {action: :unknown}
    ].each do |context|
      assert_raises(Miau::NotDefinedError) do
        controller.allowed?(**context)
      end
    end
  end

  it "rejects non-policy classes" do
    Object.const_set(:InvalidPolicy, Class.new)

    assert_raises(Miau::NotDefinedError) do
      controller.allowed?(policy: :invalid)
    end
  ensure
    Object.send(:remove_const, :InvalidPolicy)
  end

  it "prioritizes explicit context over params" do
    instance = build_controller(
      controller: "unknown",
      action: "unknown"
    )

    assert instance.allowed?(policy: :posts, action: :si)
  end

  private

  def build_controller(context = {})
    PostsController.new(
      :user, {controller: "posts", action: "si"}.merge(context)
    )
  end
end
