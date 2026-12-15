module Miau
  extend ActiveSupport::Concern

  included do
    helper_method :allowed? if respond_to?(:helper_method)
  end

  def authorize!(...)
    @_miau_authorization_performed = false
    authorize_context!(new_context(...))
  end

  def allowed?(...)
    perform_authorization(new_context(...))
  end

  def authorize_controller!
    @_miau_authorization_performed = false
    authorize_context!(new_context(run: :controller))
  end

  def verify_authorized
    raise_not_performed unless miau_authorization_performed?
  end

  def miau_authorization_performed?
    !!@_miau_authorization_performed
  end

  private

  # resource_arg = nil, resource: resource_arg, policy: nil,
  def new_context(resource = nil, policy: nil, action: nil, run: nil)
    Context.new(
      resource: resource,
      controller: policy.nil? ? params[:controller] : policy,
      action: action.nil? ? params[:action] : action,
      run: run
    )
  end

  def perform_authorization(context)
    PolicyRun.execute(miau_user, context)
  end

  def authorize_context!(context)
    unless perform_authorization(context)
      raise_authorization(context.controller, context.action)
    end

    @_miau_authorization_performed = true
  end
end
