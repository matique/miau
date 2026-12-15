class MiauTestController < ActionController::Base
  include Miau

  after_action :verify_authorized

  def index
    authorize!
    head :ok
  end

  def show
    head :ok
  end

  def admin
    head :ok
  end

  private

  def miau_user
    :admin
  end
end
