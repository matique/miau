class ApplicationPolicy
  attr_accessor :user, :resource, :action

  class << self
    def miau(actions, conditions)
      actions = normalize_names(actions).freeze
      conditions = normalize_names(conditions).freeze

      validate_actions!(actions, conditions)

      actions.each do |action|
        define_method(action) do
          conditions.all? { |condition| public_send(condition) }
        end
      end
    end

    private

    def normalize_names(names)
      Array(names).map do |name|
        unless name.is_a?(String) || name.is_a?(Symbol)
          raise ArgumentError, "invalid method name: #{name.inspect}"
        end

        name.to_sym
      end
    end

    def validate_actions!(actions, conditions)
      raise ArgumentError, "actions cannot be empty" if actions.empty?
      raise ArgumentError, "methods cannot be empty" if conditions.empty?

      unless actions.uniq == actions
        raise ArgumentError, "duplicate actions"
      end

      unless conditions.uniq == conditions
        raise ArgumentError, "duplicate conditions"
      end

      if (actions & conditions).any?
        raise ArgumentError, "actions cannot reference themselves"
      end

      duplicates = actions.select do |action|
        method_defined?(action) ||
          private_method_defined?(action) ||
          protected_method_defined?(action)
      end

      return if duplicates.empty?

      raise Miau::OverwriteError,
        "policy actions already defined: #{duplicates.join(", ")}"
    end
  end
end
