module Miau
  private

  def perform_authorization(resource, controller, action, context_action: action)
    policy_class = resolve_policy(controller)

    PolicyRun.execute(
      miau_user,
      resource,
      policy_class.new,
      action,
      context_action:
    )
  end

  def resolve_policy(controller)
    name = "#{controller.to_s.camelcase}Policy"

    unless Object.const_defined?(name, false)
      raise_missing_policy(controller)
    end

    policy_class = Object.const_get(name, false)

    unless policy_class.is_a?(Class) &&
        policy_class <= ApplicationPolicy
      raise_invalid_policy(name)
    end

    policy_class
  end
end
