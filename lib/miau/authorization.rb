module Miau
  extend ActiveSupport::Concern

  included do
    helper_method :allowed? if respond_to?(:helper_method)
  end

  def authorize!(resource = nil, **context)
    controller, action = miau_context(**context)

    unless perform_authorization(resource, controller, action)
      raise_authorization(controller, action)
    end

    @_miau_authorization_performed = true
  end

  def allowed?(resource = nil, policy: nil, action: nil)
    perform_authorization(
      resource,
      *miau_context(policy:, action:)
    )
  end

  def authorize_controller!
    controller, action = miau_context
    bool = perform_authorization(
      nil,
      controller,
      :controller,
      context_action: action
    )
    unless bool
      raise_authorization(controller, action)
    end

    @_miau_authorization_performed = true
  end

  def verify_authorized
    raise_not_performed unless miau_authorization_performed?
  end

  def miau_authorization_performed?
    !!@_miau_authorization_performed
  end

  private

  def miau_context(policy: nil, action: nil)
    controller = policy.presence || params[:controller]
    action = action.presence || params[:action]

    unless controller.present? && action.present?
      raise Miau::NotDefinedError, "missing authorization context"
    end

    [controller.to_s.to_sym, action.to_s.to_sym]
  end
end
