require "test_helper"

module Aa
  class BbsControllerTest < ActionDispatch::IntegrationTest
    test "index" do
      out, _err = capture_io { get aa_bbs_path }

      assert_response :success
      assert_equal "Aa::Bbs#index\n", out
    end

    test "show" do
      out, _err = capture_io { get aa_bb_path(id: 1) }

      assert_response :success
      assert_equal "Aa::Bbs#show\n", out
    end
  end
end
