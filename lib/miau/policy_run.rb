module Miau
  class PolicyRun
    def self.execute(user, resource, policy, action, context_action: action)
      action = normalize_action(action)

      unless policy_action?(policy, action)
        Miau.raise_no_action(policy, action)
      end

      policy.user = user
      policy.resource = resource
      policy.action = context_action

      !!policy.public_send(action)
    end

    class << self
      private

      def normalize_action(action)
        unless action.is_a?(String) || action.is_a?(Symbol)
          raise ArgumentError, "invalid action"
        end

        action.to_sym
      end

      def policy_action?(policy, action)
        return false unless policy.class <= ApplicationPolicy

        policy.class.ancestors.each do |klass|
          break if klass == ApplicationPolicy
          return true if klass.public_method_defined?(action, false)
        end

        false
      end
    end
  end
end
