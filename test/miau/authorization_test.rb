require "test_helper"

describe Miau, "authorization" do
  let(:user) { :user }
  let(:user2) { :user2 }
  let(:post) { Post.new(user, 1) }
  let(:post2) { Post.new(user2, 2) }
  let(:params) { {controller: "posts", action: "si"} }
  let(:controller) { PostsController.new(user, params) }

  it "authorizes permitted actions" do
    assert_authorized(controller, post)
  end

  it "raises when authorization is denied" do
    params[:action] = "no"

    assert_not_authorized(controller, post)
  end

  it "checks authorization without raising" do
    assert controller.allowed?(post)
    refute controller.miau_authorization_performed?
  end

  it "returns false when authorization is denied" do
    params.merge!(controller: "denied_posts", action: "show")

    refute controller.allowed?(post)
  end

  it "raises when policy or action is undefined" do
    [
      {controller: "posts", action: "unknown"},
      {controller: "unknown", action: "si"}
    ].each do |context|
      params.replace(context)

      assert_raises(Miau::NotDefinedError) { controller.authorize!(post) }
      refute controller.miau_authorization_performed?
    end
  end

  it "allows explicit context to override params" do
    params.merge!(controller: "unknown", action: "unknown")

    assert controller.authorize!(post, policy: :posts, action: :si)
  end

  it "raises when authorization was not performed" do
    assert_raises(Miau::AuthorizationNotPerformedError) do
      controller.verify_authorized
    end
  end

  it "preserves_authorization_state_after_a_failed_check" do
    # params.merge!(action: :si2)
    params[:action] = :si2

    controller.authorize!(post)

    assert controller.miau_authorization_performed?

    refute controller.allowed?(post2)

    assert_raises(Miau::NotAuthorizedError) do
      controller.authorize!(post2)
    end

    assert controller.miau_authorization_performed?
  end

  private

  def assert_authorized(controller, resource = nil)
    assert controller.authorize!(resource)
    assert controller.miau_authorization_performed?
  end

  def assert_not_authorized(controller, resource = nil)
    assert_raises(Miau::NotAuthorizedError) do
      controller.authorize!(resource)
    end
    refute controller.miau_authorization_performed?
  end
end
