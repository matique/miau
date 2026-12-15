require "test_helper"

describe ApplicationPolicy do
  let(:policy) { PostsPolicy.new }

  it "exposes independent attributes" do
    {user: :user, resource: :post, action: :show}.each do |attribute, value|
      policy.public_send(:"#{attribute}=", value)
      assert_equal value, policy.public_send(attribute)
    end

    first, second = PostsPolicy.new, PostsPolicy.new
    first.user = :admin

    assert_nil second.user
  end

  it "supports generated actions and inheritance" do
    assert policy.si
    assert policy.asi
    assert policy.bsi
    assert InheritedPostsPolicy.new.si
    refute policy.sino
  end

  it "evaluates conditions with short-circuiting" do
    calls = []

    klass = Class.new(ApplicationPolicy) do
      define_method(:first?) do
        calls << :first
        false
      end
      define_method(:second?) do
        calls << :second
        true
      end

      miau :combined, %i[first? second?]
    end

    refute klass.new.combined
    assert_equal [:first], calls
  end

  it "supports inherited public conditions" do
    parent = Class.new(ApplicationPolicy) do
      def allowed? = true
    end

    klass = Class.new(parent) do
      miau :show, :allowed?
    end

    assert klass.new.show
  end

  it "rejects invalid definitions" do
    [
      [[], :si],
      [:show, []],
      [%i[show show], :si],
      [:show, %i[si si]],
      [:show, :show],
      [123, :si],
      [:show, Object.new],
      [:show, nil]
    ].each do |actions, conditions|
      assert_raises(ArgumentError) do
        ApplicationPolicy.miau(actions, conditions)
      end
    end
  end

  it "prevents overwriting existing methods" do
    assert_raises(Miau::OverwriteError) do
      PostsPolicy.miau(:si, :no)
    end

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

  it "rejects non-public conditions at execution time" do
    %i[private protected].each do |visibility|
      klass = Class.new(ApplicationPolicy) do
        define_method(:restricted?) { true }
        send(visibility, :restricted?)

        miau :show, :restricted?
      end

      assert_raises(NoMethodError) { klass.new.show }
    end
  end
end
