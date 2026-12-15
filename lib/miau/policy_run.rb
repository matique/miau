module Miau
  class PolicyRun
    def self.execute(user, context)
      policy = context.policy

      policy.user = user
      policy.resource = context.resource
      policy.action = context.action

      !!policy.public_send(context.run)
    end
  end
end
