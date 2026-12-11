class PostsPolicy < ApplicationPolicy
  miau %i[asi bsi], :si
  miau :sino, %i[si no]
  miau %i[new create], :create?

  def controller
    true
  end

  def si
    true
  end

  def si2
    resource.user == user
  end

  def no
    false
  end

  def create?
    true
  end

  def admin?
    user == :admin
  end

  def owner?
    resource == user
  end
end

class DeniedPostsPolicy < ApplicationPolicy
  def show
    false
  end
end

class InheritedPostsPolicy < PostsPolicy
end

module SharedPolicyMethods
  def shared_action
    true
  end
end

class ModulePostsPolicy < ApplicationPolicy
  include SharedPolicyMethods
end

class UsersPolicy < ApplicationPolicy
  class << self
    attr_accessor :last_action
  end

  def controller
    self.class.last_action = action
    true
  end
end
