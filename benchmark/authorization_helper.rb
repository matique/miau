require_relative "benchmark_helper"

class PostsController
  include Miau

  attr_reader :params

  def initialize
    @params = {
      controller: "posts",
      action: "update"
    }
  end

  def miau_user
    USER
  end
end

CONTROLLER = PostsController.new
