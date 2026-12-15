class MiauTestPolicy < ApplicationPolicy
  def index
    true
  end

  def show
    true
  end

  def controller
    user == :admin
  end
end
