require "test_helper"

class MiauControllerTest < ActiveSupport::TestCase
  class TestController
    include Miau

    attr_accessor :params

    def initialize
      @params = {controller: "users", action: "index"}
    end

    private

    def miau_user
      "Test User"
    end
  end

  test "authorize_controller! executes controller policy method" do
    controller = TestController.new

    assert controller.authorize_controller!

    assert_equal :index, UsersPolicy.last_action
    assert controller.miau_authorization_performed?
  end
end
