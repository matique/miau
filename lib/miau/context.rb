module Miau
  class Context
    attr_reader :resource, :controller, :action, :policy, :run

    def initialize(controller:, action:, resource: nil, run: nil)
      # def initialize(resource: nil, controller:, action:, run: nil)
      @resource = resource
      @controller = controller
      @action = normalize_action(action)
      @run = normalize_run(run)
      @policy = resolve_policy.new

      validate_method!

      freeze
    end

    private

    def normalize_action(action)
      unless action.is_a?(String) || action.is_a?(Symbol)
        Miau.raise_no_action(controller, action)
      end

      action.to_sym
    end

    def normalize_run(run)
      value = run.nil? ? action : run

      unless value.is_a?(String) || value.is_a?(Symbol)
        Miau.raise_no_action(controller, value)
      end

      value.to_sym
    end

    def resolve_policy
      name = "#{controller.to_s.camelcase}Policy"

      unless Object.const_defined?(name, false)
        Miau.raise_missing_policy(controller)
      end

      policy_class = Object.const_get(name, false)

      unless policy_class.is_a?(Class) &&
          policy_class <= ApplicationPolicy
        Miau.raise_invalid_policy(name)
      end

      policy_class
    end

    def validate_method!
      policy.class.ancestors.each do |ancestor|
        break if ancestor == ApplicationPolicy

        return nil if ancestor.public_method_defined?(run, false)
      end

      Miau.raise_no_action(controller, run)
    end
  end
end
