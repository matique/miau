require "test_helper"

class MiauAuthorizationTest < ActionDispatch::IntegrationTest
  test "successful after_action verification" do
    get "/miau_test"

    assert_response :success
  end

  test "failed after_action verification" do
    get "/miau_test/show"

    assert_response :internal_server_error
  end

  test "successful before_action authorize_controller!" do
    MiauTestController.before_action :authorize_controller!

    get "/miau_test/admin"

    assert_response :success
  ensure
    MiauTestController.skip_before_action :authorize_controller!
  end
end
