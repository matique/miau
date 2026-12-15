module Miau
  class Error < StandardError; end

  class AuthorizationNotPerformedError < Error; end
  class NotAuthorizedError < Error; end
  class NotDefinedError < Error; end
  class OverwriteError < Error; end

  def self.raise_no_action(policy, action)
    raise NotDefinedError,
      "missing authorization action: #{policy}##{action}"
  end

  def self.raise_missing_policy(controller)
    raise NotDefinedError,
      "missing policy: #{controller.to_s.camelize}Policy"
  end

  def self.raise_invalid_policy(name)
    raise NotDefinedError,
      "invalid policy: #{name} must inherit from ApplicationPolicy"
  end

  private

  def raise_authorization(controller, action)
    raise NotAuthorizedError,
      "not authorized: #{controller}##{action}"
  end

  def raise_not_performed
    raise AuthorizationNotPerformedError,
      "authorization was not performed"
  end
end
