require "test_helper"

describe Miau, "authorization" do
  let(:user) { :user }
  let(:post) { Post.new(user, 1) }
  let(:post2) { Post.new(:user2, 2) }
  let(:params) { {controller: "posts", action: "si"} }
  let(:controller) { PostsController.new(user, params) }

  it "authorizes permitted actions" do
    assert controller.authorize!(post)
    assert controller.miau_authorization_performed?
  end

  it "rejects denied actions" do
    params[:action] = :no

    assert_raises(Miau::NotAuthorizedError) do
      controller.authorize!(post)
    end
  end

  it "resets verification state after denied authorization" do
    controller.authorize!(post)
    params[:action] = :no

    assert_raises(Miau::NotAuthorizedError) do
      controller.authorize!(post)
    end

    refute controller.miau_authorization_performed?
  end

  it "checks permissions without changing verification state" do
    assert controller.allowed?(post)
    refute controller.miau_authorization_performed?

    params[:action] = :si2

    refute controller.allowed?(post2)
    refute controller.miau_authorization_performed?
  end

  it "preserves successful authorization after optional checks" do
    controller.authorize!(post)

    params[:action] = :si2

    refute controller.allowed?(post2)
    assert controller.miau_authorization_performed?
  end

  it "resets verification state when context construction fails" do
    controller.authorize!(post)

    assert_raises(Miau::NotDefinedError) do
      controller.authorize!(post, policy: :unknown)
    end

    refute controller.miau_authorization_performed?

    assert_raises(Miau::AuthorizationNotPerformedError) do
      controller.verify_authorized
    end
  end

  it "preserves authorization state after successful optional checks" do
    assert controller.authorize!(post)

    assert controller.allowed?(post)

    assert controller.miau_authorization_performed?
  end

  it "raises when policy or action is undefined" do
    [
      {controller: "posts", action: "unknown"},
      {controller: "unknown", action: "si"}
    ].each do |context|
      params.replace(context)

      assert_raises(Miau::NotDefinedError) do
        controller.authorize!(post)
      end

      refute controller.miau_authorization_performed?
    end
  end

  it "supports explicit context and verification" do
    params.merge!(controller: "unknown", action: "unknown")

    assert controller.authorize!(
      post,
      policy: :posts,
      action: :si
    )
    assert_nil controller.verify_authorized
  end
end
