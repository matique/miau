require "test_helper"

describe ApplicationPolicy do
  let(:policy) { PostsPolicy.new }

  it "exposes user, resource and action" do
    {user: :user, resource: :post, action: :show}.each do |attribute, value|
      policy.public_send(:"#{attribute}=", value)
      assert_equal value, policy.public_send(attribute)
    end
  end

  it "supports authorization methods and aliases" do
    assert policy.si
    assert policy.asi
    assert policy.bsi
    assert InheritedPostsPolicy.new.si
  end

  it "supports multiple methods for one action" do
    refute policy.sino
  end

  it "evaluates all methods for generated actions" do
    klass = Class.new(ApplicationPolicy) do
      miau :combined, %i[first? second?]
    end

    instance = klass.new
    instance.define_singleton_method(:first?) { true }
    instance.define_singleton_method(:second?) { false }

    refute instance.combined
  end

  it "raises when an action is already defined" do
    assert_raises(Miau::OverwriteError) { PostsPolicy.miau(:si, :no) }
  end

  it "does not overwrite inherited methods" do
    %i[public private protected].each do |visibility|
      parent = Class.new(ApplicationPolicy) do
        define_method(:restricted) { true }
        send(visibility, :restricted)
      end

      assert_raises(Miau::OverwriteError) do
        Class.new(parent).miau(:restricted, :si)
      end
    end
  end

  it "keeps policy attributes independent" do
    first, second = PostsPolicy.new, PostsPolicy.new
    first.user = :admin

    assert_nil second.user
  end

  it "rejects invalid action or method lists" do
    [
      [[], :si],
      [:custom, []],
      [%i[custom custom], :si]
    ].each do |actions, methods|
      assert_raises(ArgumentError) do
        ApplicationPolicy.miau(actions, methods)
      end
    end
  end

  it "does not allow generated actions to call non-public methods" do
    %i[private protected].each do |visibility|
      klass = Class.new(ApplicationPolicy) do
        define_method(:restricted?) { true }
        send(visibility, :restricted?)
        miau :show, :restricted?
      end

      assert_raises(NoMethodError) { klass.new.show }
    end
  end

  it "short-circuits generated methods" do
    calls = []

    klass = Class.new(ApplicationPolicy) do
      define_method(:first?) {
        calls << :first
        false
      }
      define_method(:second?) {
        calls << :second
        true
      }
      miau :combined, %i[first? second?]
    end

    refute klass.new.combined
    assert_equal [:first], calls
  end

  it "supports inherited public methods in generated actions" do
    parent = Class.new(ApplicationPolicy) do
      def allowed? = true
    end

    klass = Class.new(parent) do
      miau :show, :allowed?
    end

    assert klass.new.show
  end
end
